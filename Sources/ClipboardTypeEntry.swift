import Foundation
import CodingKeysGenerator

@CodingKeys
struct ClipboardTypeEntry: Codable, Equatable, Sendable {
    enum ContentKind: String, Codable, Equatable {
        case string
        case data
        case plist
    }

    let type: String?

    let contentKind: ContentKind

    let content: Data?
    
    init(type: String, content: Data, contentKind: ContentKind) {
        self.type = type
        self.content = content
        self.contentKind = contentKind
    }
    
    static func == (lhs: ClipboardTypeEntry, rhs: ClipboardTypeEntry) -> Bool {
        return lhs.type == rhs.type &&
               lhs.contentKind == rhs.contentKind &&
               lhs.content == rhs.content
    }
    
    static func data(_ content: Data, type: String) -> Self {
        return Self(type: type, content: content, contentKind: .data)
    }
    
    static func string(_ content: String, type: String) -> Self {
        return Self(type: type, content: content.data, contentKind: .string)
    }
}
