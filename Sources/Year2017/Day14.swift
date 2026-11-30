import StandardLibraries

/// Day 14: Disk Defragmentation.
///
/// The input is a key that, combined with each row number, is run through the Knot Hash from
/// day 10 to describe the used squares of a 128 by 128 disk: each hexadecimal digit of a row's
/// hash is four squares, where a set bit is a used square. Part 1 counts used squares and part 2
/// counts regions, which are groups of used squares that touch horizontally or vertically.
public struct Day14 {
    public init() {}

    private static let size = 128

    /// Part 1: the number of used squares on the disk.
    public func part1(_ input: String) -> Int {
        usedSquares(for: input).count
    }

    /// Part 2: the number of separate regions of used squares.
    ///
    /// Squares are taken one at a time. A square that is not yet part of a region starts a new
    /// one, and a flood fill from it finds every square connected to it, which are then removed
    /// from the pool of unassigned squares.
    public func part2(_ input: String) -> Int {
        let used = usedSquares(for: input)
        var unassigned = used
        var regions = 0

        while let square = unassigned.first {
            let region = BreadthFirstSearch.reachable(from: square) { point in
                [point.up(), point.down(), point.left(), point.right()].filter(used.contains)
            }
            unassigned.subtract(region)
            regions += 1
        }

        return regions
    }

    /// The positions of every used square on the disk.
    ///
    /// Each digit of a row's hash is split into its four bits, most significant first, so digit
    /// `d` of the row covers the columns `4d ..< 4d + 4`.
    private func usedSquares(for key: String) -> Set<Point> {
        var used = Set<Point>()

        for row in 0..<Self.size {
            let hash = "\(key)-\(row)".knotHash()
            for (digitIndex, digit) in hash.compactMap(\.hexDigitValue).enumerated() {
                for bit in 0..<4 where digit & (8 >> bit) != 0 {
                    used.insert(Point(digitIndex * 4 + bit, row))
                }
            }
        }

        return used
    }
}
