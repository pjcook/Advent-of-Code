import StandardLibraries

/// Day 18: Like a GIF For Your Yard.
///
/// A 100×100 grid of lights animates by a rule like Conway's Game of Life. A light that is on
/// stays on with 2 or 3 lit neighbours; a light that is off turns on with exactly 3. Every light
/// changes simultaneously each step.
public struct Day18 {
    public init() {}

    /// Part 1: how many lights are on after `steps` steps?
    public func part1(_ input: [String], steps: Int = 100) -> Int {
        var grid = parse(input)
        for _ in 0..<steps {
            grid = step(grid)
        }
        return litCount(in: grid)
    }

    /// Part 2: the same, but the four corner lights are stuck on.
    ///
    /// The corners are forced on at the start and again after every step, overriding whatever
    /// the rules just decided.
    public func part2(_ input: [String], steps: Int = 100) -> Int {
        var grid = forceCornersOn(parse(input))
        for _ in 0..<steps {
            grid = forceCornersOn(step(grid))
        }
        return litCount(in: grid)
    }

    private func litCount(in grid: Grid<Bool>) -> Int {
        grid.items.filter { $0 }.count
    }

    /// Returns a copy of the grid with all four corners switched on.
    public func forceCornersOn(_ grid: Grid<Bool>) -> Grid<Bool> {
        var newGrid = grid
        newGrid[0, 0] = true
        newGrid[0, grid.columns - 1] = true
        newGrid[grid.rows - 1, 0] = true
        newGrid[grid.rows - 1, grid.columns - 1] = true
        return newGrid
    }

    /// Advances every light by one step.
    ///
    /// Each decision reads from the *old* grid and writes to a copy, so a light changing never
    /// affects the count seen by its neighbours in the same step.
    public func step(_ grid: Grid<Bool>) -> Grid<Bool> {
        var newGrid = grid
        let bounds = Point(grid.columns, grid.rows)

        for y in 0..<grid.rows {
            for x in 0..<grid.columns {
                let point = Point(x, y)
                let litNeighbours = point.neighbors(max: bounds).filter { grid[$0] }.count

                if grid[point] {
                    newGrid[point] = litNeighbours == 2 || litNeighbours == 3
                } else {
                    newGrid[point] = litNeighbours == 3
                }
            }
        }
        return newGrid
    }

    /// Reads the map of `#` (on) and `.` (off) into a grid of booleans.
    public func parse(_ input: [String]) -> Grid<Bool> {
        let items = input.flatMap { $0.map { $0 == "#" } }
        return Grid(columns: input[0].count, items: items)
    }
}
