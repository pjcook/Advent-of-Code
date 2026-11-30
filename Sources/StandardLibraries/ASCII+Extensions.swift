import Foundation

public extension String {
    /// The UTF-8 bytes of the string as integers.
    ///
    /// For plain ASCII text this is the list of character codes, which is what you need when
    /// feeding text to a program as numbers or hashing it by character code.
    ///
    /// ```swift
    /// "A,B\n".toAscii()   // [65, 44, 66, 10]
    /// ```
    func toAscii() -> [Int] {
        utf8.map { Int($0) }
    }
}

public extension Int {
    /// The single-character string for this Unicode code point, or `nil` if it isn't a valid one.
    ///
    /// The inverse of `String.toAscii()` for ASCII text. Negative values and values in the
    /// surrogate range (`0xD800...0xDFFF`) return `nil`.
    ///
    /// ```swift
    /// 65.toAscii()    // "A"
    /// 10.toAscii()    // "\n"
    /// (-1).toAscii()  // nil
    /// ```
    func toAscii() -> String? {
        guard self >= 0 else { return nil }
        if let us = UnicodeScalar(self) {
            return String(Character(us))
        }
        return nil
    }
}
