import Foundation

extension Character {
    /// Creates a character from a `Substring`.
    ///
    /// Handy when you have sliced a single-character piece out of a string, for example from
    /// `"text"[offset, length]`. Traps if `value` doesn't contain exactly one character.
    ///
    /// ```swift
    /// let letter = Character("hello"[1, 1])   // "e"
    /// ```
    public init(_ value: Substring) {
        self.init(String(value))
    }
}
