import Foundation
import ArgumentParser
import AppKit
import AsyncHTTPClient

@MainActor
class SyncState: Sendable {
    var lastChangeCount: Int
    
    init() {
        self.lastChangeCount = NSPasteboard.general.changeCount
    }
}

struct Sync: AsyncParsableCommand {
    @ArgumentParser.Option(name: .shortAndLong, help: "Server URL")
    var server: String = "http://127.0.0.1:8080"
    
    func run() async throws {
        let clientID = UUID().uuidString
        let client = HTTPClient(eventLoopGroupProvider: .singleton)
        
        print("Sync started. Client ID: \(clientID)")
        
        // Initialize state on MainActor to get correct initial count
        let state = await MainActor.run { SyncState() }
        
        // Polling Task
        let pollingTask = Task {
            while !Task.isCancelled {
                try await Task.sleep(for: .seconds(1)) // 1 second
                let entries: [ClipboardTypeEntry]? = await MainActor.run {
                    let current = NSPasteboard.general.changeCount
                    if current != state.lastChangeCount {
                        state.lastChangeCount = current
                        return [ClipboardTypeEntry].from(pasteboard: .general)
                    }
                    return nil
                }
                guard let entries else { continue }
                do {
                    var request = HTTPClientRequest(url: "\(server)/event")
                    request.method = .POST
                    request.headers.add(name: kKeyClientID, value: clientID)
                    request.headers.add(name: "Content-Type", value: "application/json")
                    let bodyData = try JSONEncoder().encode(entries)
                    request.body = .bytes(bodyData)
                    _ = try await client.execute(request, timeout: .seconds(10))
                    print("Sent changes to server.")
                } catch {
                    print("Error sending: \(error)")
                }
            }
        }
        
        // Listen Task
        while !Task.isCancelled {
            let startTime = SuspendingClock.now
            do {
                var request = HTTPClientRequest(url: "\(server)/listen")
                request.headers.add(name: kKeyClientID, value: clientID)
                let response = try await client.execute(request, timeout: .seconds(60))
                if response.status == .ok {
                    let data = try await response.body.collect(upTo: 1024 * 1024 * 1024)
                    let entries = try JSONDecoder().decode([ClipboardTypeEntry].self, from: data)
                    if !entries.isEmpty {
                        await MainActor.run {
                            entries.to(pasteboard: .general)
                            state.lastChangeCount = NSPasteboard.general.changeCount
                            print("Received remote changes and updated pasteboard.")
                        }
                    }
                }
            } catch {
                if (SuspendingClock.now - startTime) < .seconds(10) {
                    try await Task.sleep(for: .seconds(1))
                }
            }
        }
        
        pollingTask.cancel()
    }
}
