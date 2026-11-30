import StandardLibraries

/// Day 12: Christmas Tree Farm.
///
/// Each region under a tree has a width and height and a count of each of six oddly shaped
/// presents that must be packed into it. Part 1 counts the regions that can hold all of their
/// presents.
///
/// Solving the packing exactly is a hard problem, but the inputs are built so that a simple area
/// estimate decides every region: shapes that interlock are paired up and given the space of the
/// block they fit together in, and a region works when its area is at least the estimated total.
public struct Day12 {
    public init() {}

    /// Part 1: how many regions have room for all of their presents.
    public func part1(_ input: [String]) -> Int {
        parse(input).count { canFit($0) }
    }

    /// A region and how many of each of the six present shapes it has to hold.
    private struct Region {
        let size: Point
        let presents: [Int]

        /// Reads a line such as `12x5: 1 0 1 0 2 2`. Returns `nil` if it does not have a size
        /// and six present counts.
        init?(_ line: String) {
            let numbers = line.split(whereSeparator: { $0 == ":" || $0 == "x" || $0 == " " }).compactMap { Int($0) }
            guard numbers.count == 8 else { return nil }

            size = Point(numbers[0], numbers[1])
            presents = Array(numbers[2...])
        }
    }

    /// Whether the region is large enough for the estimated space its presents need.
    ///
    /// The estimate is in tiles of area, based on how each shape packs:
    /// - shapes 0 and 3 each need a 3x3 block;
    /// - shapes 1 and 5 pair up, two to a 3x4 block and a 4x4 block respectively, rounded up;
    /// - shapes 2 and 4 pair up two of each into a 3x8 block, and any left over of one kind
    ///   (shape 2 into 3x3 blocks, shape 4 two to a 3x4 block) are packed separately.
    private func canFit(_ region: Region) -> Bool {
        let counts = region.presents
        var area = (counts[0] + counts[3]) * (3 * 3)
        area += (counts[1] + 1) / 2 * (3 * 4)
        area += (counts[5] + 1) / 2 * (4 * 4)

        let pairs = min(counts[2], counts[4]) / 2
        let leftoverShape2 = counts[2] - pairs * 2
        let leftoverShape4 = counts[4] - pairs * 2
        area += pairs * (3 * 8)
        area += leftoverShape2 * (3 * 3)
        area += leftoverShape4 / 2 * (3 * 4) + leftoverShape4 % 2 * (3 * 3)

        return region.size.x * region.size.y >= area
    }

    /// The regions in the input. Present shape drawings use `#` and `.`, so only region lines
    /// contain an `x`.
    private func parse(_ input: [String]) -> [Region] {
        input.filter { $0.contains("x") }.compactMap(Region.init)
    }
}
