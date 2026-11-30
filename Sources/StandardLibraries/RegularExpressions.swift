import Foundation

/// A friendlier wrapper around `NSRegularExpression` for pulling values out of lines of text.
///
/// Create it once from a pattern, then match it against strings and read the capture groups
/// as strings, integers or characters:
///
/// ```swift
/// let expression = try RegularExpression(#"(\w+) would (gain|lose) (\d+) happiness"#)
/// let match = try expression.match("Alice would gain 54 happiness")
/// try match.string(at: 0)    // "Alice"
/// try match.string(at: 1)    // "gain"
/// try match.integer(at: 2)   // 54
/// ```
public struct RegularExpression {

    private let expression: NSRegularExpression

    /// Creates an expression from a pattern.
    ///
    /// - Throws: An error if `pattern` isn't a valid regular expression.
    public init(_ pattern: Pattern) throws {
        try self.init(pattern: pattern)
    }

    /// Creates an expression from a pattern. Identical to ``init(_:)``.
    public init(pattern: Pattern) throws {
        expression = try NSRegularExpression(pattern: pattern.rawValue, options: [])
    }

    /// The first match found anywhere in `string`.
    ///
    /// - Throws: ``NoMatch`` if the pattern doesn't occur in `string`.
    public func match(_ string: String) throws -> Match {
        let range = NSRange(location: 0, length: string.utf16.count)
        guard
            let result = expression.firstMatch(in: string, options: [], range: range)
        else {
            throw NoMatch(input: string)
        }
        return Match(string: string, result: result)
    }

    /// Whether the pattern occurs anywhere in `string`.
    ///
    /// Add `^` and `$` to the pattern to require that it matches the whole string.
    ///
    /// ```swift
    /// try RegularExpression("^\\d+$").matches("123")    // true
    /// try RegularExpression("^\\d+$").matches("12a")    // false
    /// ```
    public func matches(_ string: String) -> Bool {
        let range = NSRange(location: 0, length: string.utf16.count)
        return expression.firstMatch(in: string, options: [], range: range) != nil
    }

    /// Every non-overlapping match in `string`, from left to right.
    ///
    /// ```swift
    /// let numbers = try RegularExpression("(\\d+)").matches(in: "10 apples, 3 pears")
    /// try numbers.map { try $0.integer(at: 0) }   // [10, 3]
    /// ```
    public func matches(in string: String) -> [Match] {
        let range = NSRange(location: 0, length: string.utf16.count)
        return expression
            .matches(in: string, options: [], range: range)
            .map { Match(string: string, result: $0) }
    }
}

// MARK: - Errors
extension RegularExpression {
    /// Thrown by ``RegularExpression/match(_:)`` when the pattern doesn't occur in the input.
    public struct NoMatch: Error {
        public let input: String

        /// Creates the error for `input`. Public so callers can reuse it when their own
        /// validation of a parsed line fails.
        public init(input: String) {
            self.input = input
        }
    }
    /// Thrown when asking for a capture group that doesn't exist.
    public struct OutOfBounds: Error {}
    /// Thrown by ``RegularExpression/Match/integer(at:)`` when the capture group isn't a valid `Int`.
    public struct NotAnInteger: Error {}
}

// MARK: - Pattern
extension RegularExpression {

    /// A regular expression pattern. It can be written as a plain string literal.
    public struct Pattern {
        fileprivate let rawValue: String
        public init(_ pattern: String) { rawValue = pattern }
    }
}

extension RegularExpression.Pattern: ExpressibleByStringLiteral {

    public init(stringLiteral value: String) {
        self.rawValue = value
    }
}

// MARK: - Capture Group
extension RegularExpression {

    /// The text captured by one set of parentheses in the pattern.
    public struct CaptureGroup {
        public let string: String
        public let range: Range<String.Index>
    }
}

extension RegularExpression.CaptureGroup: CustomStringConvertible {
    /// The captured text.
    public var description: String { String(string[range]) }
}

// MARK: - Match
extension RegularExpression {

    /// A single match of the pattern, with the text captured by each group.
    public struct Match {
        /// The string that was searched.
        public let string: String
        /// The range of the whole match within ``string``.
        public let range: Range<String.Index>
        /// The captured groups in the order their opening parentheses appear.
        ///
        /// Groups that didn't take part in the match (for example in an unused `(a)?`) are left out,
        /// which shifts the index of any groups after them.
        public let captureGroups: [CaptureGroup]
    }
}

extension RegularExpression.Match {

    fileprivate init(string: String, result: NSTextCheckingResult) {
        self.string = string
        range = Range(result.range, in: string)!
        captureGroups = (1..<result.numberOfRanges)
            .map { result.range(at: $0) }
            .compactMap { Range($0, in: string) }
            .map { RegularExpression.CaptureGroup(string: string, range: $0) }
    }
}

extension RegularExpression.Match {

    /// The text of a capture group. Indexes start at 0 for the first set of parentheses, not for the whole match.
    ///
    /// - Throws: ``RegularExpression/OutOfBounds`` if there is no group at `index`.
    public func string(at index: Int) throws -> String {
        guard index >= 0 && index < captureGroups.count else {
            throw RegularExpression.OutOfBounds()
        }
        return captureGroups[index].description
    }

    /// A capture group parsed as an `Int`.
    ///
    /// - Throws: ``RegularExpression/OutOfBounds`` if there is no group at `index`, or
    ///   ``RegularExpression/NotAnInteger`` if its text isn't a valid integer.
    public func integer(at index: Int) throws -> Int {
        guard let integer = try Int(string(at: index)) else {
            throw RegularExpression.NotAnInteger()
        }
        return integer
    }

    /// A capture group as a single `Character`.
    ///
    /// Traps if the group contains more than one character.
    ///
    /// - Throws: ``RegularExpression/OutOfBounds`` if there is no group at `index`.
    public func character(at index: Int) throws -> Character {
        try Character(string(at: index))
    }
}
