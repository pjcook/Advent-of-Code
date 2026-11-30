import StandardLibraries

/// Day 8: Treetop Tree House.
///
/// The input is a grid of tree heights. Part 1 counts trees visible from outside the grid (no
/// tree of equal or greater height between them and an edge along a row or column); part 2 finds
/// the best "scenic score" (the product of how far you can see in each of the four directions).
/// Both are answered by walking outwards from every interior tree in the four directions.
public struct Day8 {
    public init() {}

    /// Part 1: the number of trees visible from outside the grid.
    ///
    /// Every edge tree is visible. An interior tree is visible if, in at least one direction,
    /// every tree between it and the edge is strictly shorter.
    public func part1(_ grid: Grid<Int>) -> Int {
        let edgeTrees = grid.columns * 2 + grid.rows * 2 - 4
        let interiorVisible = interiorPoints(of: grid).count { point in
            let height = grid[point]
            return Direction.allCases.contains { direction in
                trees(from: point, direction: direction, in: grid).allSatisfy { $0 < height }
            }
        }
        return edgeTrees + interiorVisible
    }

    /// Part 2: the highest scenic score of any tree.
    ///
    /// Looking in one direction, you can see every tree up to and including the first one that is
    /// at least as tall as yours (or all the way to the edge). Edge trees score 0, so only the
    /// interior needs checking.
    public func part2(_ grid: Grid<Int>) -> Int {
        interiorPoints(of: grid).map { point in
            let height = grid[point]
            return Direction.allCases.reduce(1) { score, direction in
                let line = trees(from: point, direction: direction, in: grid)
                let blocker = line.firstIndex { $0 >= height }
                return score * (blocker.map { $0 + 1 } ?? line.count)
            }
        }.max() ?? 0
    }

    /// Every point that is not on the edge of the grid.
    private func interiorPoints(of grid: Grid<Int>) -> [Point] {
        guard grid.columns > 2, grid.rows > 2 else { return [] }
        return (1..<grid.rows - 1).flatMap { y in
            (1..<grid.columns - 1).map { x in Point(x, y) }
        }
    }

    /// The tree heights from the neighbour of `point` out to the edge of the grid in `direction`,
    /// nearest first.
    private func trees(from point: Point, direction: Direction, in grid: Grid<Int>) -> [Int] {
        var heights = [Int]()
        var current = point.moved(direction)
        while current.x >= 0, current.y >= 0, current.x < grid.columns, current.y < grid.rows {
            heights.append(grid[current])
            current = current.moved(direction)
        }
        return heights
    }
}
