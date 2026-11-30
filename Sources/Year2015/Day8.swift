import StandardLibraries

/// Day 8: Matchsticks.
///
/// Each line is a string literal as it appears in source code, including its quotes and escape
/// sequences (`\\`, `\"` and `\x27`-style hex escapes). The puzzle compares the length of the
/// literal in code with the length of the string it represents in memory (part 1) or with the
/// length of the literal re-encoded as a new literal (part 2).
public struct Day8 {
    public init() {}

    /// Part 1: characters of code minus characters in memory, summed over all lines.
    ///
    /// Characters in memory come from `parse`, which resolves the escape sequences.
    public func part1(_ input: [String]) throws -> Int {
        try input.reduce(0) { total, line in
            total + line.count - (try parse(line).count)
        }
    }

    /// Part 2: characters of the re-encoded literal minus characters of code, summed over all lines.
    ///
    /// Re-encoding escapes every backslash and quote with a backslash, then wraps the result in a
    /// new pair of quotes. Counting that is just the escaped length plus two.
    public func part2(_ input: [String]) throws -> Int {
        input.reduce(0) { total, line in
            let escapes = line.filter { $0 == "\\" || $0 == "\"" }.count
            return total + escapes + 2
        }
    }

    /// The string a literal represents: quotes removed and escape sequences resolved.
    ///
    /// Scans left to right, so each escape is consumed exactly once. Scanning matters because
    /// text such as `\\x41` is an escaped backslash followed by `x41`, not a hex escape.
    ///
    /// ```swift
    /// try parse(#""aaa\"aaa""#)   // aaa"aaa
    /// try parse(#""\x27""#)       // '
    /// ```
    public func parse(_ value: String) throws -> String {
        var characters = Array(value.dropFirst().dropLast())
        var result = ""

        while !characters.isEmpty {
            let character = characters.removeFirst()
            guard character == "\\" else {
                result.append(character)
                continue
            }

            guard let escaped = characters.first else { throw RegularExpression.NoMatch(input: value) }
            if escaped == "x" {
                guard characters.count >= 3 else { throw RegularExpression.NoMatch(input: value) }
                result += hex2ascii(input: String(characters[1...2]))
                characters.removeFirst(3)
            } else {
                result.append(escaped)
                characters.removeFirst()
            }
        }

        return result
    }

    /// Converts pairs of hexadecimal digits into the characters with those code points.
    ///
    /// ```swift
    /// hex2ascii(input: "41")   // "A"
    /// ```
    public func hex2ascii(input: String) -> String {
        let characters = Array(input)
        return stride(from: 0, to: characters.count - 1, by: 2)
            .compactMap { UInt32(String(characters[$0...$0 + 1]), radix: 16) }
            .compactMap(UnicodeScalar.init)
            .map(Character.init)
            .reduce(into: "") { $0.append($1) }
    }
}
