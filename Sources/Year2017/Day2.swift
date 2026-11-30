/// Day 2: Corruption Checksum.
///
/// Each row of the spreadsheet is reduced to a single number and the checksum is the sum of those
/// numbers. Part 1 uses the difference between the largest and smallest value in the row; part 2
/// uses the result of dividing the only pair of values in the row that divide evenly.
public struct Day2 {
    public init() {}

    /// Part 1: the sum of each row's largest minus smallest value.
    public func part1(_ input: [String]) -> Int {
        parse(input).reduce(0) { total, row in
            total + ((row.max() ?? 0) - (row.min() ?? 0))
        }
    }

    /// Part 2: the sum of each row's evenly divisible pair, divided.
    ///
    /// Every value is tried as a divisor of every other value in the row. The puzzle guarantees
    /// exactly one pair divides evenly, so the first match found is the answer for that row.
    /// Zero is skipped as a divisor to avoid dividing by zero.
    public func part2(_ input: [String]) -> Int {
        parse(input).reduce(0) { total, row in
            total + (evenQuotient(in: row) ?? 0)
        }
    }

    /// The result of dividing the larger value by the smaller in the pair of values that divide
    /// with no remainder, or `nil` if there is no such pair.
    private func evenQuotient(in row: [Int]) -> Int? {
        let sorted = row.sorted(by: >)
        for (index, dividend) in sorted.enumerated() {
            for divisor in sorted[(index + 1)...] where divisor > 0 && divisor < dividend && dividend.isMultiple(of: divisor) {
                return dividend / divisor
            }
        }
        return nil
    }
}

extension Day2 {
    /// Splits each line on runs of whitespace (spaces or tabs) into integers.
    func parse(_ input: [String]) -> [[Int]] {
        input.map { line in
            line.split(whereSeparator: \.isWhitespace).compactMap { Int($0) }
        }
    }
}
