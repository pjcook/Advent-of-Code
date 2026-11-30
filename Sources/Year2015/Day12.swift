import Foundation
import StandardLibraries

/// Day 12: JSAbacusFramework.io.
///
/// The Elves' accounting book is a JSON document and the puzzle sums every number in it.
public struct Day12 {
    public init() {}

    /// Part 1: the sum of all numbers in the document.
    ///
    /// The structure doesn't matter here, so a regular expression that finds every (possibly
    /// negative) integer in the raw text is enough and avoids parsing the JSON at all.
    public func part1(_ input: String) throws -> Int {
        let regex = try RegularExpression(pattern: #"(-?\d+)"#)
        return try regex.matches(in: input).reduce(0) { try $0 + $1.integer(at: 0) }
    }

    /// Part 2: the sum of all numbers, ignoring any object that has the value `"red"` on one of
    /// its properties (together with everything inside that object).
    ///
    /// This does depend on structure, so the document is parsed as JSON and walked recursively.
    public func part2(_ input: String) throws -> Int {
        let json = try JSONSerialization.jsonObject(with: Data(input.utf8), options: .fragmentsAllowed)
        return sum(of: json)
    }

    /// Recursively sums the numbers in a parsed JSON value.
    ///
    /// Arrays contribute the sum of their elements. Objects contribute the sum of their values,
    /// unless one of the values is `"red"`, in which case the whole object counts as zero.
    /// Red only matters in objects: an array containing `"red"` is summed as normal.
    private func sum(of json: Any) -> Int {
        switch json {
        case let number as Int:
            return number
        case let array as [Any]:
            return array.reduce(0) { $0 + sum(of: $1) }
        case let object as [String: Any]:
            if object.values.contains(where: { ($0 as? String) == "red" }) { return 0 }
            return object.values.reduce(0) { $0 + sum(of: $1) }
        default:
            return 0
        }
    }
}
