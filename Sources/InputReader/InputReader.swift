import Foundation

/// Errors thrown by the `readInputAs…` helper functions.
public enum InputErrors: Error {
    /// No resource with the requested name exists in the bundle.
    case invalidFilename
    /// The file exists but its contents could not be read as text.
    case invalidFileData
}

/// Puzzle input loaded from a bundle resource or created directly from a string.
///
/// `Input` is the usual entry point for a day's solution. Load the real puzzle
/// input from a test bundle, or pass the example from the puzzle text straight in:
///
/// ```swift
/// let example = Input("""
///     199
///     200
///     208
///     """)
/// example.integers        // [199, 200, 208]
///
/// let real = Input("Day1", with: "input", Bundle.module)
/// real.lines.count
/// ```
public struct Input {
    /// The raw text of the input.
    public let input: String

    /// Loads the contents of a bundle resource.
    ///
    /// This initializer traps if the resource is missing or can't be read, because a
    /// missing puzzle input is a programmer error rather than something to recover from.
    ///
    /// - Parameters:
    ///   - filename: The resource name, without extension (unless `withExtension` is `nil`
    ///     and the name already includes one).
    ///   - withExtension: The resource's file extension, for example `"input"`.
    ///   - bundle: The bundle containing the resource, normally `Bundle.module`.
    ///   - trimming: When `true` (the default) leading and trailing whitespace and
    ///     newlines are removed, so a trailing newline doesn't produce an empty last line.
    public init(_ filename: String, with withExtension: String? = nil, _ bundle: Bundle, trimming: Bool = true) {
        let url = bundle.url(forResource: filename, withExtension: withExtension)!
        let contents = try! String(contentsOf: url, encoding: .utf8)
        input = trimming ? contents.trimmingCharacters(in: .whitespacesAndNewlines) : contents
    }

    /// Wraps a string directly, which is handy for the examples in the puzzle text.
    public init(_ input: String) {
        self.input = input
    }

    /// The input split into lines. See `String.lines`.
    public var lines: [String] {
        input.lines
    }

    /// Every line that parses as an `Int`; lines that don't (such as blank lines) are skipped.
    public var integers: [Int] {
        lines.compactMap(Int.init)
    }

    /// Splits the whole input on `delimiter` and converts each piece with `cast`.
    ///
    /// Empty pieces are dropped. If `cast` returns an optional (such as `Int.init`), `T` is
    /// that optional type, so a piece that fails to convert is kept as `nil` rather than skipped.
    /// Use `compactMap` on the result if you want to discard them.
    ///
    /// ```swift
    /// Input("1,2,4").delimited(",") { Int($0)! }        // [1, 2, 4]
    /// Input("1,x,4").delimited(",", cast: Int.init)     // [1, nil, 4]
    /// ```
    public func delimited<T>(_ delimiter: Character, cast: (String) -> T) -> [T] {
        return input.split(separator: delimiter).compactMap { cast(String($0)) }
    }
}

public extension String {
    /// The string split at every newline.
    ///
    /// Unlike `split`, empty lines are kept, so `"a\n\nb"` gives `["a", "", "b"]`. A trailing
    /// newline therefore produces a trailing empty string; trim the input first if that matters.
    var lines: [String] {
        components(separatedBy: .newlines)
    }

    /// Every line that parses as an `Int`; lines that don't are skipped.
    var integers: [Int] {
        lines.compactMap(Int.init)
    }
}

/// Reads a bundle resource and splits it on `delimiter`.
///
/// Leading and trailing whitespace is trimmed first and empty pieces are dropped.
///
/// - Parameters:
///   - filename: The full resource name including any extension.
///   - delimiter: The character to split on. Defaults to a newline.
///   - bundle: The bundle containing the resource.
/// - Throws: ``InputErrors/invalidFilename`` if the resource doesn't exist, or the
///   underlying Cocoa error if the file can't be read as text.
public func readInputAsStrings(filename: String, delimiter: Character = "\n", bundle: Bundle) throws -> [String] {
    try readTrimmedContents(of: filename, in: bundle)
        .split(separator: delimiter)
        .map { String($0) }
}

/// Reads a bundle resource and parses each piece, split on `delimiter`, as an `Int`.
///
/// Pieces that aren't valid integers are skipped. See ``readInputAsStrings(filename:delimiter:bundle:)``
/// for the splitting and error behavior.
public func readInputAsIntegers(filename: String, delimiter: Character = "\n", bundle: Bundle) throws -> [Int] {
    try readTrimmedContents(of: filename, in: bundle)
        .split(separator: delimiter)
        .compactMap { Int(String($0)) }
}

private func readTrimmedContents(of filename: String, in bundle: Bundle) throws -> String {
    guard let url = bundle.url(forResource: filename, withExtension: nil) else {
        throw InputErrors.invalidFilename
    }
    return try String(contentsOf: url, encoding: .utf8).trimmingCharacters(in: .whitespacesAndNewlines)
}
