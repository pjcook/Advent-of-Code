import StandardLibraries

/// Day 10: Hoof It.
///
/// The input is a topographic map of heights 0-9. A trail starts at a 0, ends at a 9 and climbs by
/// exactly 1 at each orthogonal step. Part 1 scores each trailhead by how many distinct 9s it can
/// reach; part 2 rates it by how many distinct trails lead from it.
public struct Day10 {
    public init() {}

    /// Part 1: the sum of the scores of all trailheads.
    ///
    /// The cells reachable by climbing are found with a breadth-first search, so each 9 is
    /// counted once however many routes lead to it.
    public func part1(_ input: [String]) -> Int {
        let grid = Grid<Int>(input)

        return grid.points(for: 0).reduce(0) { total, trailhead in
            let reachable = BreadthFirstSearch.reachable(from: trailhead) { climbs(from: $0, in: grid) }
            return total + reachable.count { grid[$0] == 9 }
        }
    }

    /// Part 2: the sum of the ratings of all trailheads.
    ///
    /// Counting distinct trails means counting routes, not cells, so every route is followed.
    public func part2(_ input: [String]) -> Int {
        let grid = Grid<Int>(input)
        return grid.points(for: 0).reduce(0) { $0 + checkPath($1, current: 0, grid: grid).count }
    }
}

extension Day10 {
    /// The neighbours exactly one higher than `point`.
    private func climbs(from point: Point, in grid: Grid<Int>) -> [Point] {
        let height = grid[point]
        return point.cardinalNeighbors(max: grid.bottomRight).filter { grid[$0] == height + 1 }
    }

    /// Every trail from `point` (at height `current`) to a 9, listed by its final cell.
    ///
    /// A cell reached by several trails appears once per trail.
    func checkPath(_ point: Point, current: Int, grid: Grid<Int>) -> [Point] {
        climbs(from: point, in: grid).flatMap { neighbour in
            grid[neighbour] == 9 ? [neighbour] : checkPath(neighbour, current: grid[neighbour], grid: grid)
        }
    }
}
