//
//  Data.swift
//  pbsync
//
//  Created by MeowCat on 2025/5/2.
//

import Foundation

public extension BinaryInteger {
    var string: String {
        String(self)
    }
}

public extension String {
    var data: Data {
        Data(self.utf8)
    }
    
    var int: Int? {
        Int(self)
    }
    
    var intValue: Int {
        int ?? 0
    }
}

public extension Data {
    var string: String {
        String(decoding: self, as: UTF8.self)
    }
    
    var hex: String {
        let utf8Digits = Array("0123456789abcdef".utf8)
        return String(unsafeUninitializedCapacity: 2 * self.count) { (ptr) -> Int in
            var p = ptr.baseAddress!
            for byte in self {
                p[0] = utf8Digits[Int(byte / 16)]
                p[1] = utf8Digits[Int(byte % 16)]
                p += 2
            }
            return 2 * self.count
        }
    }
}
