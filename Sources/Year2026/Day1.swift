import Algorithms
import StandardLibraries

/// Day 1 of Advent of Code 2026.
///
/// Both parts work from the same idea: count how many times each distinct value
/// appears in the input, pick the three values with the highest (part 1) or lowest
/// (part 2) counts, and multiply those values together. The parts differ only in
/// whether they select the three largest or the three smallest counts.
///
/// - Note: If several values share a count at the cut-off, which of them are chosen
///   is not defined. Swift randomises dictionary iteration order per process, so the
///   result can vary between runs for such inputs.
public struct Day1 {
    public init() {}

    /// Part 1: the product of the three most frequent values.
    ///
    /// 1. Builds a dictionary mapping each distinct value to its number of occurrences.
    /// 2. Uses `max(count:sortedBy:)` from Swift Algorithms to select the three
    ///    (value, count) pairs with the highest counts, without sorting every pair.
    /// 3. Multiplies the selected values (the dictionary keys, not the counts) together,
    ///    starting from 1.
    ///
    /// - Parameter input: The puzzle input, one integer per element.
    /// - Returns: The product of the three most frequently occurring values.
    /// - Complexity: O(n + k), where n is the input size and k is the number of
    ///   distinct values (the selection of three elements is effectively linear in k).
    public func part1(_ input: [Int]) -> Int {
        input
            .reduce(into: [Int: Int]()) { $0[$1, default: 0] += 1 }
            .max(count: 3) { $0.value < $1.value }
            .reduce(1) { $0 * $1.key }
    }

    /// Part 2: the product of the three least frequent values.
    ///
    /// Identical to ``part1(_:)`` except that it selects from the other end of the ranking:
    ///
    /// 1. Builds a dictionary mapping each distinct value to its number of occurrences.
    /// 2. Uses `min(count:sortedBy:)` from Swift Algorithms to select the three
    ///    (value, count) pairs with the lowest counts, without sorting every pair.
    /// 3. Multiplies the selected values (the dictionary keys, not the counts) together,
    ///    starting from 1.
    ///
    /// - Parameter input: The puzzle input, one integer per element.
    /// - Returns: The product of the three least frequently occurring values.
    /// - Complexity: O(n + k), where n is the input size and k is the number of
    ///   distinct values (the selection of three elements is effectively linear in k).
    public func part2(_ input: [Int]) -> Int {
        input
            .reduce(into: [Int: Int]()) { $0[$1, default: 0] += 1 }
            .min(count: 3) { $0.value < $1.value }
            .reduce(1) { $0 * $1.key }
    }
}
