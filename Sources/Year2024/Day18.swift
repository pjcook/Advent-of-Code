import StandardLibraries

/// Day 18: RAM Run.
///
/// Bytes fall one at a time onto a square memory space, corrupting the cell they land on. We must
/// walk from the top-left corner to the bottom-right corner without crossing a corrupted cell.
/// Part 1 is the length of the shortest path once the first batch of bytes has fallen. Part 2
/// finds the first byte whose fall cuts off every path.
///
/// Part 1 is a breadth-first search, since every step costs the same. For part 2, once the exit is
/// unreachable it stays unreachable as more bytes fall, so binary search over the number of bytes
/// that have fallen finds the first one that blocks the way.
public struct Day18 {
    public init() {}

    /// Part 1: the fewest steps to the exit, with every byte in `input` fallen.
    ///
    /// - Parameters:
    ///   - input: The byte positions that have fallen, as `x,y` lines.
    ///   - size: The width and height of the memory space.
    public func part1(_ input: [String], size: Int) -> Int {
        shortestPath(blockedBy: Set(parse(input)), size: size) ?? -1
    }

    /// Part 2: the coordinates (`x,y`) of the first byte that makes the exit unreachable.
    ///
    /// Finds the smallest number of fallen bytes `k` for which no path exists; the `k`th byte is
    /// the one that blocked it.
    public func part2(_ input: [String], size: Int) -> String {
        let points = parse(input)
        var low = 0
        var high = points.count

        guard shortestPath(blockedBy: Set(points), size: size) == nil else { return "failed" }

        // Invariant: with `low` bytes fallen a path exists (or low == 0), with `high` bytes there is none.
        while high - low > 1 {
            let middle = (low + high) / 2
            if shortestPath(blockedBy: Set(points.prefix(middle)), size: size) == nil {
                high = middle
            } else {
                low = middle
            }
        }

        guard high > 0 else { return "failed" }
        return "\(points[high - 1].x),\(points[high - 1].y)"
    }
}

extension Day18 {
    /// The length of the shortest path from the top-left to the bottom-right cell, or `nil` if the
    /// corrupted cells block every path.
    func shortestPath(blockedBy corrupted: Set<Point>, size: Int) -> Int? {
        let start = Point(0, 0)
        let exit = Point(size - 1, size - 1)
        guard !corrupted.contains(start), !corrupted.contains(exit) else { return nil }

        return BreadthFirstSearch.shortestDistance(from: start, isGoal: { $0 == exit }) { point in
            point.cardinalNeighbors(max: Point(size, size)).filter { !corrupted.contains($0) }
        }
    }

    /// Reads `x,y` lines into points.
    func parse(_ input: [String]) -> [Point] {
        input.compactMap { line in
            let components = line.split(separator: ",").compactMap { Int($0) }
            return components.count == 2 ? Point(components[0], components[1]) : nil
        }
    }
}
