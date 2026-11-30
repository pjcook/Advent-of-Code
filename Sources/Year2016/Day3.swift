import StandardLibraries

/// Day 3: Squares With Three Sides.
///
/// Each row of numbers is a candidate triangle. A triangle is possible when the two shorter sides
/// together are longer than the longest side. Part 2 reads the numbers down the columns instead,
/// in groups of three rows.
public struct Day3 {
    public init() {}

    /// Part 1: how many rows are valid triangles.
    public func part1(_ input: [String]) -> Int {
        parse(input).count(where: isValid)
    }

    /// Part 2: how many triangles are valid when each column, taken three rows at a time, is a
    /// triangle.
    public func part2(_ input: [String]) -> Int {
        let rows = parse(input)
        var count = 0

        for start in stride(from: 0, to: rows.count - 2, by: 3) {
            for column in 0..<3 where isValid([rows[start][column], rows[start + 1][column], rows[start + 2][column]]) {
                count += 1
            }
        }

        return count
    }

    /// The triangle inequality: it is enough to check the longest side against the other two.
    func isValid(_ sides: [Int]) -> Bool {
        let sorted = sides.sorted()
        return sorted[0] + sorted[1] > sorted[2]
    }
}

extension Day3 {
    /// Splits each line on whitespace (the columns are padded with a variable number of spaces).
    func parse(_ input: [String]) -> [[Int]] {
        input.map { line in
            line.split(separator: " ").compactMap { Int($0) }
        }
    }
}
