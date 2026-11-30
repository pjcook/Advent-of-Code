import StandardLibraries

/// Day 4: Ceres Search.
///
/// The input is a word-search grid. Part 1 counts every occurrence of `XMAS` in any of the eight
/// directions: each `X` is a possible start, and from it we read the next three cells along each
/// direction. Part 2 counts X-shaped crosses of `MAS`, found by treating each `A` as the centre
/// and reading the two diagonals through it.
public struct Day4 {
    public init() {}

    /// The eight (dx, dy) steps: horizontal, vertical and diagonal, in both senses.
    private static let directions: [(dx: Int, dy: Int)] = [
        (-1, 0), (1, 0), (0, -1), (0, 1), (-1, -1), (-1, 1), (1, -1), (1, 1),
    ]

    /// Part 1: the number of times `XMAS` appears in the grid.
    public func part1(_ input: [String]) -> Int {
        let grid = Grid<String>(input)
        var results = 0

        for x in 0..<grid.columns {
            for y in 0..<grid.rows where grid[x, y] == "X" {
                results += Self.directions.count { reads("MAS", in: grid, x: x, y: y, dx: $0.dx, dy: $0.dy) }
            }
        }

        return results
    }

    /// Part 2: the number of X-shaped crosses where both diagonals spell `MAS` (forwards or backwards).
    ///
    /// Both diagonals must read `MAS` or `SAM`, so we only need the centre `A` and the four
    /// corners. Cells on the border can never be a centre.
    public func part2(_ input: [String]) -> Int {
        let grid = Grid<String>(input)
        guard grid.columns > 2, grid.rows > 2 else { return 0 }
        let options = ["MAS", "SAM"]
        var results = 0

        for x in 1..<grid.columns - 1 {
            for y in 1..<grid.rows - 1 where grid[x, y] == "A" {
                let diagonal1 = grid[x - 1, y - 1] + "A" + grid[x + 1, y + 1]
                let diagonal2 = grid[x + 1, y - 1] + "A" + grid[x - 1, y + 1]
                if options.contains(diagonal1), options.contains(diagonal2) {
                    results += 1
                }
            }
        }

        return results
    }

    /// Part 1 again, finding the `X`s through the grid's flat item list and stepping with `Point`s.
    public func chrisPart1(_ input: [String]) -> Int {
        let grid = Grid<String>(input)
        let starts = grid.items.indices
            .filter { grid.items[$0] == "X" }
            .map { grid.point(for: $0) }

        return starts.reduce(0) { total, start in
            total + Self.directions.count { reads("MAS", in: grid, x: start.x, y: start.y, dx: $0.dx, dy: $0.dy) }
        }
    }

    /// Whether the three cells after `(x, y)` in the direction `(dx, dy)` spell `word`.
    ///
    /// The last cell is checked against the grid bounds first, so the cells in between are safe
    /// to read.
    private func reads(_ word: String, in grid: Grid<String>, x: Int, y: Int, dx: Int, dy: Int) -> Bool {
        let length = word.count
        let endX = x + dx * length
        let endY = y + dy * length
        guard (0..<grid.columns).contains(endX), (0..<grid.rows).contains(endY) else { return false }

        let letters = (1...length).map { grid[x + dx * $0, y + dy * $0] }
        return letters.joined() == word
    }
}
