import StandardLibraries

/// Day 2: I Was Told There Would Be No Math.
///
/// Each line is a present's dimensions as `LxWxH`. Part 1 totals the wrapping paper needed and
/// part 2 the ribbon. Both only need the three side areas or the two smallest dimensions.
public struct Day2 {
    public init() {}

    /// Splits `LxWxH` into its dimensions, sorted smallest first.
    ///
    /// Sorting means the two smallest sides (needed by both parts) are always the first two entries.
    private func dimensions(of line: String) -> [Int] {
        line.split(separator: "x").compactMap { Int($0) }.sorted()
    }

    /// Part 1: total square feet of wrapping paper.
    ///
    /// A present needs paper for its surface area, `2lw + 2wh + 2hl`, plus slack equal to the area
    /// of its smallest side. With the dimensions sorted, the smallest side is `d[0] * d[1]`.
    public func part1(_ input: [String]) -> Int {
        input.filter { !$0.isEmpty }.reduce(0) { total, line in
            let d = dimensions(of: line)
            let sides = [d[0] * d[1], d[0] * d[2], d[1] * d[2]]
            return total + 2 * sides.reduce(0, +) + d[0] * d[1]
        }
    }

    /// Part 2: total feet of ribbon.
    ///
    /// The ribbon is the shortest perimeter around the present, which is twice the sum of the two
    /// smallest dimensions, plus a bow equal to the present's volume.
    public func part2(_ input: [String]) -> Int {
        input.filter { !$0.isEmpty }.reduce(0) { total, line in
            let d = dimensions(of: line)
            return total + 2 * (d[0] + d[1]) + d[0] * d[1] * d[2]
        }
    }
}
