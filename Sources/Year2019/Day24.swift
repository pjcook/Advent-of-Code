/// Day 24: Planet of Discord.
///
/// Bugs live on a 5x5 grid and change every minute based on how many bugs are in the four tiles
/// next to them: a bug survives only if exactly one neighbour has a bug, and an empty tile
/// becomes infested if one or two neighbours have a bug. In part 1 the grid is flat; in part 2
/// the centre tile hides a smaller copy of the grid and the whole thing recurses (see `BugGrid`).
///
/// Each 5x5 grid is stored as a 25-bit number, one bit per tile with bit `y * 5 + x` for the tile
/// at column `x` and row `y`. This number is also exactly the "biodiversity rating" the puzzle
/// asks for, which is why part 1 needs no conversion.

/// The puzzle input for the eris scan:
/// ```
/// .###.
/// ##...
/// ...##
/// .#.#.
/// #.#.#
/// ```
private let puzzleScan = [".###.", "##...", "...##", ".#.#.", "#.#.#"]

/// Whether the tile at column `x`, row `y` has a bug. Positions off the grid are empty.
func hasBug(_ grid: UInt32, x: Int, y: Int) -> Bool {
    guard (0..<5).contains(x), (0..<5).contains(y) else { return false }
    return grid & (1 << UInt32(y * 5 + x)) != 0
}

/// The rule for a single tile: a bug survives with exactly one neighbouring bug; an empty tile
/// is infested by one or two.
func bugSurvives(isBug: Bool, neighbours: Int) -> Bool {
    isBug ? neighbours == 1 : (1...2).contains(neighbours)
}

/// Converts five rows of `#` and `.` into a 25-bit grid.
func bugGrid(from rows: [String]) -> UInt32 {
    var grid: UInt32 = 0
    for (y, row) in rows.enumerated() {
        for (x, tile) in row.enumerated() where tile == "#" {
            grid |= 1 << UInt32(y * 5 + x)
        }
    }
    return grid
}

/// Part 1: the biodiversity rating of the first layout to appear twice.
///
/// Simulates minute by minute on the flat grid, remembering every layout seen. The rules are
/// deterministic, so the first repeat means the cycle has been found, and the layout that repeats
/// is the answer. Because layouts are bit-packed, the number itself is the rating.
public func day24Part1() -> Int {
    var grid = bugGrid(from: puzzleScan)
    var seen = Set<UInt32>()

    while seen.insert(grid).inserted {
        var next: UInt32 = 0
        for y in 0..<5 {
            for x in 0..<5 {
                let neighbours = [(0, -1), (1, 0), (0, 1), (-1, 0)].count { hasBug(grid, x: x + $0.0, y: y + $0.1) }
                if bugSurvives(isBug: hasBug(grid, x: x, y: y), neighbours: neighbours) {
                    next |= 1 << UInt32(y * 5 + x)
                }
            }
        }
        grid = next
    }

    return Int(grid)
}

/// The puzzle input as rows, shared with part 2.
func puzzleBugRows() -> [String] { puzzleScan }
