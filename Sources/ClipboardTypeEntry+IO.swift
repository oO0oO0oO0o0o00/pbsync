import Foundation
import Cocoa

extension [ClipboardTypeEntry] {
    static func from(pasteboard: NSPasteboard) -> Self {
        guard let item = pasteboard.pasteboardItems?.first else { return [] }
        return item.types.compactMap { type in
            if let data = item.data(forType: type) {
                return ClipboardTypeEntry.data(data, type: type.rawValue)
            } else if let string = item.string(forType: type) {
                return ClipboardTypeEntry.string(string, type: type.rawValue)
            } else if let plist = item.propertyList(forType: type) {
                // TODO: impl this
                return nil
            }
            return nil
        }
    }
    
    func to(pasteboard: NSPasteboard) {
        let types = compactMap {
            (typeEntry) -> (NSPasteboard.PasteboardType, ClipboardTypeEntry)? in
            guard let typeString = typeEntry.type else {
                return nil
            }
            return (NSPasteboard.PasteboardType(typeString), typeEntry)
        }
        pasteboard.declareTypes(
            types.map { $0.0 }, owner: nil)
        for (type, entry) in types {
            guard let content = entry.content else { continue }
            switch entry.contentKind {
            case .string:
                pasteboard.setString(content.string, forType: type)
            case .data:
                pasteboard.setData(content, forType: type)
            case .plist:
                break
            }
        }
    }
}
