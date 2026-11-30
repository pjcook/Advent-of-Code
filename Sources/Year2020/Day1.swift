/// Day 1: Report Repair.
///
/// The expense report is a list of numbers. Part 1 asks for the two entries that sum to 2020 and
/// part 2 for the three entries that do; in both cases the answer is the product of the entries.
/// Several implementations are kept so that their speeds can be compared: brute-force loops, a
/// set/dictionary lookup for the pair case, and a generic recursive search for any group size.
public enum Day1 {
    /// Finds the two entries that sum to `value` and returns their product (0 if none do).
    ///
    /// Brute force: every pair `(i, j)` with `i < j` is tried exactly once.
    public static func findMatch(input: [Int], value: Int) -> Int {
        for first in input.indices {
            for second in input.indices.dropFirst(first + 1) where input[first] + input[second] == value {
                return input[first] * input[second]
            }
        }
        return 0
    }

    /// Finds the three entries that sum to `value` and returns their product (0 if none do).
    ///
    /// Brute force: every triple `i < j < k` is tried exactly once.
    public static func findMatch2(input: [Int], value: Int) -> Int {
        for first in input.indices {
            for second in input.indices.dropFirst(first + 1) {
                for third in input.indices.dropFirst(second + 1)
                where input[first] + input[second] + input[third] == value {
                    return input[first] * input[second] * input[third]
                }
            }
        }
        return 0
    }

    /// Pair search using a `Set`: an entry `x` has a partner exactly when `value - x` is also in
    /// the report, which turns the quadratic search into a linear one.
    ///
    /// The scan follows the order of `input`, so the first matching entry is chosen deterministically.
    public static func findMatch3(input: [Int], value: Int) -> Int {
        let values = Set(input)
        return input
            .first(where: { values.contains(value - $0) })
            .map { $0 * (value - $0) } ?? 0
    }

    /// Same idea as `findMatch3`, but backed by a dictionary rather than a set (kept for comparison).
    public static func findMatch4(input: [Int], value: Int) -> Int {
        let dict = input.reduce(into: [Int: Int]()) { $0[$1] = 0 }
        return input
            .first(where: { dict[value - $0] != nil })
            .map { $0 * (value - $0) } ?? 0
    }

    /// Generic recursive search for a group of `levels` entries.
    ///
    /// Each recursion level picks one more entry (always after the previous one, so no group is
    /// tried twice) and carries the running combination in `currentValue`. At the final level the
    /// last entry is combined with `currentValue` using `match` (e.g. `+`) and compared with
    /// `matchValue`. On success the chosen entries are folded together with `output` (e.g. `*`).
    ///
    /// - Returns: the folded result, or -1 if no group matches.
    public static func findMatch(
        input: [Int],
        matchValue: Int,
        levels: Int,
        startIndex: Int = 0,
        currentValue: Int = 0,
        level: Int = 1,
        indexes: [Int] = [],
        match: (Int, Int) -> Int,
        output: (Int, Int) -> Int
    ) -> Int {
        for index in input.indices.dropFirst(startIndex) {
            if level == levels {
                if match(input[index], currentValue) == matchValue {
                    return (indexes + [index]).map { input[$0] }.reduce(1, output)
                }
            } else {
                let result = findMatch(
                    input: input,
                    matchValue: matchValue,
                    levels: levels,
                    startIndex: index + 1,
                    currentValue: currentValue + input[index],
                    level: level + 1,
                    indexes: indexes + [index],
                    match: match,
                    output: output
                )
                guard result == -1 else { return result }
            }
        }
        return -1
    }
}
