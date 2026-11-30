import StandardLibraries

/// Day 2: Gift Shop.
///
/// The input is a list of product ID ranges. An ID is "invalid" if its digits are made of a
/// repeated sequence, such as `55` or `123123`. The answer is the sum of the invalid IDs in all
/// the ranges. Each ID is tested by looking at its digits directly rather than by generating
/// candidate repeats.
public struct Day2 {
    public init() {}

    /// Part 1: the sum of IDs whose digits are exactly some sequence written twice.
    public func part1(_ input: String) -> Int {
        sumOfInvalidIds(in: input) { digits in
            digits.count.isMultiple(of: 2) && isRepeating(digits, patternLength: digits.count / 2)
        }
    }

    /// Part 2: the sum of IDs whose digits are some sequence written at least twice.
    ///
    /// A sequence repeated `n` times has a pattern length that divides the digit count and is at
    /// most half of it, so only those lengths need checking.
    public func part2(_ input: String) -> Int {
        sumOfInvalidIds(in: input) { digits in
            (1...max(1, digits.count / 2)).contains { length in
                digits.count > 1 && digits.count.isMultiple(of: length) && isRepeating(digits, patternLength: length)
            }
        }
    }

    /// Adds up every ID in every range of `input` for which `isInvalid` accepts the ASCII digits.
    private func sumOfInvalidIds(in input: String, where isInvalid: ([UInt8]) -> Bool) -> Int {
        parse(input).reduce(0) { total, range in
            total + range.filter { isInvalid(Array(String($0).utf8)) }.reduce(0, +)
        }
    }

    /// Whether `digits` is its first `patternLength` digits repeated to the end.
    ///
    /// That is true exactly when every digit equals the one a pattern length earlier.
    private func isRepeating(_ digits: [UInt8], patternLength: Int) -> Bool {
        (patternLength..<digits.count).allSatisfy { digits[$0] == digits[$0 - patternLength] }
    }

    /// Reads comma separated ranges such as `11-22,95-115` into closed ranges.
    private func parse(_ input: String) -> [ClosedRange<Int>] {
        input
            .split(whereSeparator: { $0 == "," || $0.isNewline })
            .compactMap { part in
                let bounds = part.split(separator: "-").compactMap { Int($0) }
                guard bounds.count == 2, bounds[0] <= bounds[1] else { return nil }
                return bounds[0]...bounds[1]
            }
    }
}
