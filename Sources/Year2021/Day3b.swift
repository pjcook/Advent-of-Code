import StandardLibraries

/// Day 3: Binary Diagnostic, using arrays of integers instead of strings.
///
/// Each row is parsed into an array of 0/1 digits, so the number of 1s in a column is just the sum
/// of that column. See `Day3` for the explanation of the puzzle.
public struct Day3b {
    public init() {}

    /// Part 1: gamma (most common bit per column, ties counting as 1) multiplied by epsilon (the
    /// opposite bits).
    public func part1(_ input: [String]) -> Int {
        let grid = parse(input)
        var gamma = ""
        var epsilon = ""

        for column in 0..<(grid.first?.count ?? 0) {
            let gammaBit = mostCommonIsOne(in: column, of: grid)
            gamma.append(gammaBit ? "1" : "0")
            epsilon.append(gammaBit ? "0" : "1")
        }

        return (gamma.binary ?? 0) * (epsilon.binary ?? 0)
    }

    /// Part 2: the oxygen generator rating multiplied by the CO2 scrubber rating.
    public func part2(_ input: [String]) -> Int {
        let grid = parse(input)
        return calculateOxygenGeneratorRating(grid) * calculateCO2ScrubberRating(grid)
    }

    /// Converts each line of `0`/`1` characters into an array of digits.
    public func parse(_ input: [String]) -> [[Int]] {
        input.map { $0.compactMap(\.wholeNumberValue) }
    }

    /// Keeps the rows matching the most common bit in each column until one remains.
    public func calculateOxygenGeneratorRating(_ input: [[Int]]) -> Int {
        rating(of: input, keepingMostCommon: true)
    }

    /// Keeps the rows matching the least common bit in each column until one remains.
    public func calculateCO2ScrubberRating(_ input: [[Int]]) -> Int {
        rating(of: input, keepingMostCommon: false)
    }

    /// Whether 1 is at least as common as 0 in the column.
    private func mostCommonIsOne(in column: Int, of rows: [[Int]]) -> Bool {
        let ones = rows.reduce(0) { $0 + $1[column] }
        return ones >= rows.count - ones
    }

    /// Filters the rows column by column until a single row remains, returning its value, or -1
    /// if that never happens.
    private func rating(of input: [[Int]], keepingMostCommon: Bool) -> Int {
        var remaining = input

        for column in 0..<(input.first?.count ?? 0) {
            let keepOne = mostCommonIsOne(in: column, of: remaining) == keepingMostCommon
            remaining = remaining.filter { ($0[column] == 1) == keepOne }

            if remaining.count == 1 {
                return remaining[0].reduce(0) { $0 * 2 + $1 }
            }
        }
        return -1
    }
}
