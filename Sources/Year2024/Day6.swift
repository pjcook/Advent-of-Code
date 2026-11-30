import StandardLibraries

/// Day 6: Guard Gallivant.
///
/// A guard starts at the `^` and walks forward, turning right whenever an obstacle (`#`) is in
/// front, until she leaves the map. Part 1 counts the distinct cells she visits. Part 2 counts
/// the single extra obstacles that would trap her in a loop.
///
/// A loop is detected by remembering every (position, facing) state: if a state repeats, the walk
/// is cyclic. Only cells on her original route can matter for part 2, since an obstacle anywhere
/// else is never encountered.
public struct Day6 {
    public init() {}

    /// A position together with the direction the guard is facing.
    struct Place: Hashable {
        let point: Point
        let direction: CompassDirection

        /// The cell in front of the guard, or `nil` if that is outside the map.
        func next(limit: Point) -> Point? {
            let nextPoint = point.add(direction: direction)
            return nextPoint.isValid(max: limit) ? nextPoint : nil
        }
    }

    /// Part 1: the number of distinct cells the guard visits before leaving the map.
    public func part1(_ input: [String]) -> Int {
        let grid = Grid<String>(input)
        guard let start = startPlace(in: grid) else { return 0 }
        let (visited, _) = walk(grid, from: start)
        return Set(visited.map(\.point)).count
    }

    /// Part 2: the number of cells where a new obstacle makes the guard walk in a loop.
    ///
    /// Each candidate cell on the original path (except the start) is blocked in turn and the
    /// walk re-run to see whether it cycles.
    public func part2(_ input: [String]) -> Int {
        var grid = Grid<String>(input)
        guard let start = startPlace(in: grid) else { return 0 }

        let (visited, _) = walk(grid, from: start)
        var candidates = Set(visited.map(\.point))
        candidates.remove(start.point)

        var results = 0
        for point in candidates {
            grid[point] = "#"
            if hasInfiniteLoop(grid, start: start) { results += 1 }
            grid[point] = "."
        }

        return results
    }

    /// Whether the guard, starting at `start`, never leaves the map.
    func hasInfiniteLoop(_ grid: Grid<String>, start: Place) -> Bool {
        walk(grid, from: start).isLoop
    }

    /// The guard's starting state: on the `^`, facing up the map.
    private func startPlace(in grid: Grid<String>) -> Place? {
        guard let index = grid.items.firstIndex(of: "^") else { return nil }
        return Place(point: grid.point(for: index), direction: .s)
    }

    /// Walks until the guard leaves the map or revisits a state.
    ///
    /// - Returns: every state visited, and whether the walk ended because a state repeated.
    private func walk(_ grid: Grid<String>, from start: Place) -> (visited: Set<Place>, isLoop: Bool) {
        var current = start
        var visited = Set<Place>()

        while visited.insert(current).inserted {
            guard let point = current.next(limit: grid.bottomRight) else { return (visited, false) }

            if grid[point] == "#" {
                current = Place(point: current.point, direction: current.direction.rotateLeft())
            } else {
                current = Place(point: point, direction: current.direction)
            }
        }

        return (visited, true)
    }
}
