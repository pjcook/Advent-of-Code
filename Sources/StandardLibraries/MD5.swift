import CryptoKit
import Foundation

/// The MD5 hash of `value`'s UTF-8 bytes as 32 lowercase hexadecimal characters.
///
/// Handy for searching for inputs whose hash starts with a given prefix. MD5 is cryptographically
/// broken, so don't use this for anything security related.
///
/// ```swift
/// generateMD5Hash(for: "abc")   // "900150983cd24fb0d6963f7d28e17f72"
/// ```
public func generateMD5Hash(for value: String) -> String {
    let hexDigits = Array("0123456789abcdef".utf8)
    let digest = Insecure.MD5.hash(data: Data(value.utf8))
    return String(unsafeUninitializedCapacity: 32) { buffer in
        var index = 0
        for byte in digest {
            buffer[index] = hexDigits[Int(byte >> 4)]
            buffer[index + 1] = hexDigits[Int(byte & 0x0F)]
            index += 2
        }
        return index
    }
}

/// Whether the MD5 hash of `value` starts with `count` zero hexadecimal digits, without building
/// the hexadecimal string. Much faster than ``generateMD5Hash(for:)`` when searching.
///
/// ```swift
/// md5HasLeadingZeros("abc3231929", count: 5)   // true
/// ```
public func md5HasLeadingZeros(_ value: String, count: Int) -> Bool {
    var bytes = Insecure.MD5.hash(data: Data(value.utf8)).makeIterator()
    for _ in 0..<(count / 2) {
        guard bytes.next() == 0 else { return false }
    }
    return count.isMultiple(of: 2) || (bytes.next().map { $0 >> 4 == 0 } ?? false)
}
