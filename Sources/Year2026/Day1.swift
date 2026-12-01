import StandardLibraries

/// Day 1 of Advent of Code 2026.
///
/// Awaiting a solution: this is a placeholder template and both parts currently return `0`.
public struct Day1 {
    public init() {}

    /// Part 1: not yet solved.
    public func part1(_ input: [Int]) -> Int {
        var results = [Int:Int]()

        for i in input {
            results[i] = results[i, default: 0] + 1
        }

        return results
            .sorted { $0.value > $1.value }
            .prefix(3)
            .reduce(1) { $0 * $1.key }
    }

    /// Part 2: not yet solved.
    public func part2(_ input: [Int]) -> Int {
        var results = [Int:Int]()

        for i in input {
            results[i] = results[i, default: 0] + 1
        }

        return results
            .sorted { $0.value < $1.value }
            .prefix(3)
            .reduce(1) { $0 * $1.key }
    }
}
