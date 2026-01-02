import Vapor
import ArgumentParser

let kKeyClientID = "x-client-id"

struct Daemon: AsyncParsableCommand {
    
    @ArgumentParser.Option(name: .shortAndLong, help: "Port to listen on")
    var port: Int = 8080

    func run() async throws {
        var env = try Environment.detect(arguments: [CommandLine.arguments[0]])
        try LoggingSystem.bootstrap(from: &env)
        let app = try await Vapor.Application.make(env)
        app.http.server.configuration.port = port
        let broadcaster = Broadcaster()
        
        app.post("event") { req -> HTTPStatus in
            let entries = try req.content.decode([ClipboardTypeEntry].self)
            let clientID = req.headers.first(name: kKeyClientID)
            await broadcaster.broadcast(entries, from: clientID)
            return .ok
        }
        
        app.get("listen") { req -> [ClipboardTypeEntry] in
            let clientID = req.headers.first(name: kKeyClientID)
            return await broadcaster.subscribe(clientID: clientID)
        }
        
        try await app.execute()
    }
}

actor Broadcaster {
    struct Listener {
        let id: UUID
        let clientID: String?
        let continuation: CheckedContinuation<[ClipboardTypeEntry], Never>
    }
    
    var listeners: [UUID: Listener] = [:]

    func subscribe(clientID: String?) async -> [ClipboardTypeEntry] {
        let id = UUID()
        return await withTaskCancellationHandler {
            await withCheckedContinuation { continuation in
                listeners[id] = Listener(id: id, clientID: clientID, continuation: continuation)
            }
        } onCancel: {
            Task {
                await self.removeListener(id)
            }
        }
    }
    
    func removeListener(_ id: UUID) {
        if let listener = listeners.removeValue(forKey: id) {
             listener.continuation.resume(returning: [])
        }
    }

    func broadcast(_ entries: [ClipboardTypeEntry], from senderID: String?) {
        var remainingListeners: [UUID: Listener] = [:]
        for (id, listener) in listeners {
            if listener.clientID == senderID {
                remainingListeners[id] = listener
            } else {
                listener.continuation.resume(returning: entries)
            }
        }
        listeners = remainingListeners
    }
}

extension ClipboardTypeEntry: Content {}
