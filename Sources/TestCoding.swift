//
//  TestCoding.swift
//  pbsync
//
//  Created by MeowCat on 2025/5/2.
//

import Foundation
import ArgumentParser
import Cocoa

struct TestCoding: AsyncParsableCommand {
    func run() async throws {
        let p = [ClipboardTypeEntry].from(pasteboard: NSPasteboard.general)
        p.debugPrint()
        p.to(pasteboard: NSPasteboard.general)
    }
}
