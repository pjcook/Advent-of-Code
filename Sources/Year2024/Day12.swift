import StandardLibraries

/// Day 12: Garden Groups.
///
/// The map is divided into regions of identical, orthogonally connected plants. Each region is
/// priced by its area multiplied by either its perimeter (part 1) or its number of straight
/// sides (part 2, the bulk discount).
///
/// Regions are found with a flood fill. The perimeter is the number of cell edges that do not
/// touch another cell of the region. The number of sides of a shape equals its number of
/// corners, which are far easier to count than edges are to trace.
public struct Day12 {
    public init() {}

    /// Part 1: the total price of all regions, using area times perimeter.
    public func part1(_ input: [String]) -> Int {
        totalPrice(input, fenceLength: perimeter)
    }

    /// Part 2: the total price of all regions, using area times number of sides.
    public func part2(_ input: [String]) -> Int {
        totalPrice(input, fenceLength: sides)
    }
}

extension Day12 {
    /// The four diagonal corner positions of a cell, each described by the two orthogonal
    /// directions that meet there.
    private static let corners: [(Direction, Direction)] = [
        (.up, .right), (.right, .down), (.down, .left), (.left, .up),
    ]

    /// The sum of each region's area times its `fenceLength`.
    private func totalPrice(_ input: [String], fenceLength: (Set<Point>) -> Int) -> Int {
        regions(in: Grid<String>(input)).reduce(0) { $0 + $1.count * fenceLength($1) }
    }

    /// Splits the map into its regions of connected, identical plants.
    private func regions(in grid: Grid<String>) -> [Set<Point>] {
        var seen = Set<Point>()
        var regions = [Set<Point>]()

        for y in 0..<grid.rows {
            for x in 0..<grid.columns {
                let start = Point(x, y)
                guard !seen.contains(start) else { continue }

                let plant = grid[start]
                let region = BreadthFirstSearch.reachable(from: start) {
                    $0.cardinalNeighbors(in: grid, matching: [plant])
                }
                seen.formUnion(region)
                regions.append(region)
            }
        }

        return regions
    }

    /// The number of cell edges around the region that border something outside it.
    private func perimeter(_ region: Set<Point>) -> Int {
        region.reduce(0) { total, point in
            total + Direction.allCases.count { !region.contains(point.moved($0)) }
        }
    }

    /// The number of straight sides of the region, counted as its number of corners.
    ///
    /// Looking at one corner of a cell and the two orthogonal neighbours and one diagonal
    /// neighbour that meet there, it is a corner of the region when either
    /// - neither orthogonal neighbour is in the region (an outside, convex corner), or
    /// - both orthogonal neighbours are in the region but the diagonal one is not (an inside,
    ///   concave corner).
    private func sides(_ region: Set<Point>) -> Int {
        region.reduce(0) { total, point in
            total + Self.corners.count { first, second in
                let hasFirst = region.contains(point.moved(first))
                let hasSecond = region.contains(point.moved(second))
                let hasDiagonal = region.contains(point.moved(first).moved(second))
                return (!hasFirst && !hasSecond) || (hasFirst && hasSecond && !hasDiagonal)
            }
        }
    }
}
