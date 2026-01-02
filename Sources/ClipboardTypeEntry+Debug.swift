import Foundation
import Cocoa

fileprivate let kDebugStringMaxLength = 100

extension [ClipboardTypeEntry] {
    func debugPrint() {
        for entry in self {
            let dataDescription = entry.content?.prefix(kDebugStringMaxLength).string ?? "<no data>"
            print("🐱 [\(entry.contentKind.rawValue)] \(entry.type ?? "<no type>") \(dataDescription)")
        }
    }
}
