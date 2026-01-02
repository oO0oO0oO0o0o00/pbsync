// The Swift Programming Language
// https://docs.swift.org/swift-book

import ArgumentParser
import Foundation

@main
struct Application: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "pbsync", subcommands: [
            Sync.self,
            Daemon.self,
            TestCoding.self,
        ])

    static func main() async {
        do {
            try await throwingMain()
        } catch {
            debugPrint(error)
        }
    }

    static func throwingMain() async throws {
        switch try parseAsRoot() {
        case var command as AsyncParsableCommand:
            try await command.run()
        case var command:
            try command.run()
        }
    }
}
