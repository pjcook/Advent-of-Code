import StandardLibraries

/// Day 9: Smoke Basin.
///
/// The input is a height map of digits. A low point is a cell lower than all of its (up to four)
/// orthogonal neighbours. Part 1 sums the risk level (height + 1) of every low point. Part 2
/// measures the basins: each low point has a basin made of every cell that flows down to it, and
/// since height 9 never belongs to a basin, a basin is the region around a low point bounded by
/// 9s and the edge. The answer is the product of the three largest basin sizes.
public struct Day9 {
    public init() {}

    /// Part 1: the sum of the risk levels of all low points.
    public func part1(_ input: [String]) -> Int {
        let grid = Grid<Int>(input)
        return lowPoints(in: grid).reduce(0) { $0 + grid[$1] + 1 }
    }

    /// Part 2: the product of the sizes of the three largest basins.
    public func part2(_ input: [String]) -> Int {
        let grid = Grid<Int>(input)
        return lowPoints(in: grid)
            .map { basinSize(around: $0, in: grid) }
            .sorted()
            .suffix(3)
            .reduce(1, *)
    }

    /// Every low point in reading order.
    ///
    /// A cell of height 9 can never be a low point (and is always on a basin boundary), and any
    /// other cell is a low point when it is strictly lower than every neighbour.
    private func lowPoints(in grid: Grid<Int>) -> [Point] {
        grid.items.indices.map(grid.point(for:)).filter { point in
            let height = grid[point]
            return height < 9
                && point.cardinalNeighbors(max: grid.bottomRight).allSatisfy { height < grid[$0] }
        }
    }

    /// The number of cells in the basin containing `lowPoint`: a flood fill that spreads to
    /// neighbouring cells until it reaches a 9 or the edge of the map.
    private func basinSize(around lowPoint: Point, in grid: Grid<Int>) -> Int {
        BreadthFirstSearch.reachable(from: lowPoint) { point in
            point.cardinalNeighbors(max: grid.bottomRight).filter { grid[$0] < 9 }
        }.count
    }
}
