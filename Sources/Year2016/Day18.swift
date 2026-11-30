/// Day 18: Like a Rogue.
///
/// Each row of tiles is generated from the row above. A tile is a trap when exactly one of the
/// tiles above-left and above-right is a trap, which is the puzzle's four rules boiled down to a
/// single comparison (the middle tile above never matters). Only the previous row is kept, so even
/// hundreds of thousands of rows are cheap, and the safe tiles are counted as rows are made.
public struct Day18 {
    public init() {}

    /// Part 1: how many safe tiles there are in the first `rowsToGenerate` rows. (Part 2 is the
    /// same with 400,000 rows.)
    public func part1(_ input: String, rowsToGenerate: Int) -> Int {
        var row = input.map { $0 == "^" }
        var safeCount = 0

        for _ in 0..<rowsToGenerate {
            safeCount += row.count { !$0 }
            row = nextRow(after: row)
        }

        return safeCount
    }
}

extension Day18 {
    /// The row below `row`, where `true` is a trap. Tiles beyond either edge count as safe.
    func nextRow(after row: [Bool]) -> [Bool] {
        row.indices.map { index in
            let left = index > row.startIndex ? row[index - 1] : false
            let right = index < row.endIndex - 1 ? row[index + 1] : false
            return left != right
        }
    }
}
