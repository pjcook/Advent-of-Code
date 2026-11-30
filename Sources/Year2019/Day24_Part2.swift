/// Part 2: the same bug rules, but the centre tile of every grid is a doorway to a smaller grid.
///
/// Level 0 is the grid in the puzzle. Level `n + 1` is the grid nested inside the centre tile of
/// level `n`, and level `n - 1` is the larger grid that contains level `n` as its centre tile.
/// That means:
/// - a tile on the edge of a grid is also next to a tile of the outer grid (the tile just beside
///   the outer grid's centre in that direction);
/// - a tile beside the centre has the whole adjoining edge of the inner grid as neighbours
///   (five tiles) instead of the centre tile.
///
/// The recursion is infinite in both directions, but bugs spread at most one level per minute,
/// so only levels within `minute` of level 0 can ever hold a bug.
public final class BugGrid {
    /// Each level's tiles as a 25-bit grid. The centre bit is always clear.
    private var levels = [Int: UInt32]()

    public init() {}

    /// The example from the puzzle.
    public func sample1() {
        levels = [0: bugGrid(from: ["....#", "#..#.", "#..##", "..#..", "#...."])]
    }

    /// The puzzle input.
    public func initialise() {
        levels = [0: bugGrid(from: puzzleBugRows())]
    }

    /// The total number of bugs on every level.
    public var bugCount: Int {
        levels.values.reduce(0) { $0 + $1.nonzeroBitCount }
    }

    /// Advances every level by one minute.
    ///
    /// All new levels are worked out from the current ones before any is replaced, since the
    /// tiles change simultaneously. One extra level is considered either side of the ones that
    /// exist, because a bug on the edge of the outermost level (or beside the centre of the
    /// innermost) can infest a tile in the level beyond.
    fileprivate func step() {
        guard let lowest = levels.keys.min(), let highest = levels.keys.max() else { return }

        var next = [Int: UInt32]()
        for level in (lowest - 1)...(highest + 1) {
            let grid = nextGrid(level: level)
            if grid != 0 { next[level] = grid }
        }
        levels = next
    }

    /// The tiles of `level` after one minute.
    private func nextGrid(level: Int) -> UInt32 {
        let grid = levels[level, default: 0]
        var next: UInt32 = 0

        for y in 0..<5 {
            for x in 0..<5 where !(x == 2 && y == 2) {
                let neighbours = neighbourBugs(x: x, y: y, level: level)
                if bugSurvives(isBug: hasBug(grid, x: x, y: y), neighbours: neighbours) {
                    next |= 1 << UInt32(y * 5 + x)
                }
            }
        }

        return next
    }

    /// How many bugs are next to the tile at `x`, `y` on `level`, following the recursive rules.
    private func neighbourBugs(x: Int, y: Int, level: Int) -> Int {
        let grid = levels[level, default: 0]
        let outer = levels[level - 1, default: 0]
        let inner = levels[level + 1, default: 0]
        var count = 0

        for (dx, dy) in [(0, -1), (1, 0), (0, 1), (-1, 0)] {
            let nx = x + dx
            let ny = y + dy

            if nx < 0 {
                count += hasBug(outer, x: 1, y: 2) ? 1 : 0
            } else if nx > 4 {
                count += hasBug(outer, x: 3, y: 2) ? 1 : 0
            } else if ny < 0 {
                count += hasBug(outer, x: 2, y: 1) ? 1 : 0
            } else if ny > 4 {
                count += hasBug(outer, x: 2, y: 3) ? 1 : 0
            } else if nx == 2 && ny == 2 {
                // Stepping into the centre means entering the inner grid along the edge we face.
                for i in 0..<5 {
                    let edgeTile = switch (dx, dy) {
                    case (1, 0): hasBug(inner, x: 0, y: i)
                    case (-1, 0): hasBug(inner, x: 4, y: i)
                    case (0, 1): hasBug(inner, x: i, y: 0)
                    default: hasBug(inner, x: i, y: 4)
                    }
                    count += edgeTile ? 1 : 0
                }
            } else {
                count += hasBug(grid, x: nx, y: ny) ? 1 : 0
            }
        }

        return count
    }
}

/// Part 2: the number of bugs present after `iterations` minutes.
public func day24Part2(bugGrid: BugGrid, iterations: Int) -> Int {
    for _ in 0..<iterations {
        bugGrid.step()
    }
    return bugGrid.bugCount
}
