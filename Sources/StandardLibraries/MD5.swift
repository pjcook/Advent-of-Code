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
    Insecure.MD5.hash(data: Data(value.utf8))
        .map { String($0, radix: 16).pad(to: 2) }
        .joined()
}
