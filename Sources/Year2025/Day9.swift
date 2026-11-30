import Algorithms
import StandardLibraries

/// Day 9: Movie Theater.
///
/// The input lists the red tiles in the order they appear around a closed loop of straight
/// (horizontal or vertical) lines. The goal is the largest rectangle that has red tiles in two
/// opposite corners. Part 1 allows any such rectangle, and part 2 additionally requires the
/// rectangle to contain only red or green tiles, which means it must stay inside the loop.
public struct Day9 {
    public init() {}

    /// Part 1: the largest area of a rectangle between any two red tiles.
    public func part1(_ input: [String]) -> Int {
        parse(input).combinations(ofCount: 2).map { $0[0].area(with: $0[1]) }.max() ?? 0
    }

    /// Part 2: the largest rectangle between two red tiles that stays inside the loop.
    ///
    /// The loop is made of axis-aligned edges, so a rectangle sticks out of it exactly when some
    /// edge cuts through the rectangle's interior. Edges running along the rectangle's border
    /// are fine, so the test shrinks the rectangle by one tile on every side and rejects it if
    /// any edge overlaps that shrunken area. A rectangle that is only one or two tiles thick
    /// has no true interior, and is handled conservatively by treating its whole width as
    /// interior.
    public func part2(_ input: [String]) -> Int {
        let points = parse(input)
        let edges = edges(of: points)
        var largest = 0

        for pair in points.combinations(ofCount: 2) {
            let (first, second) = (pair[0], pair[1])
            guard first.x != second.x, first.y != second.y else { continue }

            let area = first.area(with: second)
            guard area > largest else { continue }

            let corners = [first, second, Point(first.x, second.y), Point(second.x, first.y)]
            let interiorX = interior(first.x, second.x)
            let interiorY = interior(first.y, second.y)

            let isClear = !edges.contains { edge in
                // An edge joining two corners is part of the rectangle's own border.
                !(corners.contains(edge.start) && corners.contains(edge.end))
                    && interiorX.overlaps(edge.xRange) && interiorY.overlaps(edge.yRange)
            }

            if isClear {
                largest = area
            }
        }

        return largest
    }

    /// One straight side of the loop, with the tiles it covers as ranges on each axis.
    private struct Edge {
        let start: Point
        let end: Point

        var xRange: ClosedRange<Int> { min(start.x, end.x)...max(start.x, end.x) }
        var yRange: ClosedRange<Int> { min(start.y, end.y)...max(start.y, end.y) }
    }

    /// The sides of the loop, including the one that closes the last tile back to the first.
    private func edges(of points: [Point]) -> [Edge] {
        zip(points, points.dropFirst() + points.prefix(1)).map { Edge(start: $0, end: $1) }
    }

    /// The range of tiles strictly between two coordinates, ordered low to high.
    private func interior(_ a: Int, _ b: Int) -> ClosedRange<Int> {
        let low = min(a, b) + 1
        let high = max(a, b) - 1
        return min(low, high)...max(low, high)
    }

    /// Reads lines such as `7,1` into points.
    private func parse(_ input: [String]) -> [Point] {
        input.compactMap { line in
            let parts = line.split(separator: ",").compactMap { Int($0) }
            return parts.count == 2 ? Point(parts[0], parts[1]) : nil
        }
    }
}

private extension Point {
    /// The area of the rectangle with this tile and `point` in opposite corners, counting both
    /// corner tiles themselves.
    func area(with point: Point) -> Int {
        (abs(x - point.x) + 1) * (abs(y - point.y) + 1)
    }
}
