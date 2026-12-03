import StandardLibraries

/// Day 3 of Advent of Code 2026: Foggy Forest.
///
/// The input is a map of a forest where `#` is a tree and `.` is ground. The task is
/// to count how many times four trees sit exactly on the four corners of a square.
///
/// - Part 1 counts only grid-aligned squares (sides parallel to the rows and columns).
/// - Part 2 also counts squares at any rotation, so it adds the tilted squares to the
///   part 1 count.
///
/// ## Approach
///
/// A square is fully determined by two of its corners, so instead of testing every
/// group of four trees the solution anchors on one tree and derives where the other
/// three corners must be. It then only needs to check whether those positions hold
/// trees. Each square must be counted exactly once, so every square is assigned a
/// single *anchor* corner and a single *edge vector*, and is only found from there:
///
/// - **Grid-aligned squares** are anchored on their top-left corner. The top-right
///   corner is another tree further along the same row, which fixes the side length
///   `d`. The bottom corners must then be at `d` rows below.
/// - **Tilted squares** are anchored on the start of the edge whose vector `(dx, dy)`
///   points down and to the right, with both `dx > 0` and `dy > 0`. Going round a
///   square the four edge vectors are `v`, `v` rotated by 90°, `-v` and `-v` rotated by
///   90°, and for a tilted square exactly one of these lies strictly in that
///   quadrant. So each tilted square is found once. Squares that are grid-aligned have
///   a zero `dx` or `dy`, so can never be found by this search and are never counted
///   twice.
///
/// ## Complexity
///
/// Let `R` be the number of rows, `C` the number of columns and `n = R * C` the number
/// of cells. Grid lookups and ``Point`` calculations are O(1). Space is O(n) for the
/// grid, with only O(1) extra space used by the search itself.
///
/// | Part | Time | For a square `N x N` map |
/// |------|------|--------------------------|
/// | 1 | O(R * C²) | O(N³) |
/// | 2 | O(n²) | O(N⁴) |
///
/// - Note: Part 2 is dominated by ``checkForDiamonds(for:grid:)``, which compares
///   every tree against every cell in the quadrant below and to the right of it.
public struct Day3 {
    public init() {}

    /// Part 1: the number of grid-aligned squares of trees.
    ///
    /// Scans the map from the top left to the bottom right. At every tree it counts the
    /// squares that have that tree as their top-left corner using
    /// ``checkForSquares(for:grid:)``. Because only the top-left corner is used as the
    /// anchor, each square is counted exactly once.
    ///
    /// - Parameter input: The map, one row per string.
    /// - Returns: The number of grid-aligned squares.
    /// - Complexity: O(R * C²). Visiting every cell is O(R * C) and each tree scans along
    ///   its row, which is O(C). This is O(N³) for a square map.
    public func part1(_ input: [String]) -> Int {
        let grid = Grid<String>(input)
        var count = 0

        // Traverse the grid from top left to bottom right
        for y in (0..<grid.rows) {
            for x in (0..<grid.columns) {
                let point = Point(x,y)

                // Only check if the current point contains a tree "#"
                guard grid[point] == "#" else { continue }
                count += checkForSquares(for: point, grid: grid)
            }
        }

        return count
    }

    /// Part 2: the number of squares of trees at any rotation.
    ///
    /// This is the same scan as part 1, but at every tree it also counts the tilted
    /// squares that start from it with ``checkForDiamonds(for:grid:)``. The two counts
    /// never overlap, as grid-aligned squares are only found by
    /// ``checkForSquares(for:grid:)`` and tilted squares only by
    /// ``checkForDiamonds(for:grid:)``.
    ///
    /// - Parameter input: The map, one row per string.
    /// - Returns: The number of squares, including rotated ones.
    /// - Complexity: O(n²), where n = R * C is the number of cells. Each tree searches
    ///   the whole quadrant below and to the right of it. This is O(N⁴) for a square map.
    public func part2(_ input: [String]) -> Int {
        let grid = Grid<String>(input)
        var count = 0

        // Traverse the grid from top left to bottom right
        for y in (0..<grid.rows) {
            for x in (0..<grid.columns) {
                let point = Point(x,y)

                // Only check if the current point contains a tree "#"
                guard grid[point] == "#" else { continue }
                count += checkForSquares(for: point, grid: grid)
                count += checkForDiamonds(for: point, grid: grid)
            }
        }

        return count
    }

    /// Counts the grid-aligned squares that have `point` as their top-left corner.
    ///
    /// Every other tree to the right of `point` on the same row is a candidate top-right
    /// corner. The distance to it, `dx`, is the side length, so the bottom-left corner
    /// must be at `(point.x, point.y + dx)` and the bottom-right corner at
    /// `(xPoint.x, point.y + dx)`. A square is counted when both of those are trees.
    ///
    /// - Parameters:
    ///   - point: The tree to use as the top-left corner.
    ///   - grid: The map of the forest.
    /// - Returns: The number of squares with `point` as the top-left corner.
    /// - Complexity: O(C). The loop hops from tree to tree and so walks along the row
    ///   once, doing O(1) work for each tree.
    private func checkForSquares(for point: Point, grid: Grid<String>) -> Int {
        var count = 0
        // Traverse horizontally right from the current tree finding any subsequent trees on the same row
        var nextX = findNextTree(direction: .right, from: point, grid: grid)
        while true {
            guard let xPoint = nextX else { break }
            // form a square using DX as the length of a side
            let dx = xPoint.x - point.x
            let y = point.y + dx
            let yPoint = Point(point.x, y)
            if yPoint.isValid(max: grid.bottomRight), grid[yPoint] == "#" {
                let finalCorner = Point(xPoint.x, y)
                if grid[finalCorner] == "#" {
                    count += 1
                }
            }
            nextX = findNextTree(direction: .right, from: xPoint, grid: grid)
        }
        return count
    }

    /// Counts the tilted squares whose anchor corner is `point`.
    ///
    /// Takes `point` as `p1` and tries every tree `p2` strictly below and to the right
    /// of it. The edge `p1 -> p2` has the vector `(dx, dy)` with `dx > 0` and `dy > 0`.
    /// Rotating that vector by 90° gives `(-dy, dx)`, which locates the other two
    /// corners:
    ///
    /// ```
    /// p1 = point
    /// p2 = p1 + (dx, dy)
    /// p3 = p2 + (-dy, dx)
    /// p4 = p1 + (-dy, dx)
    /// ```
    ///
    /// For example, with `p1` at `(2, 0)` and `p2` at `(3, 2)`, we get `dx = 1` and
    /// `dy = 2`, `p3` at `(1, 3)` and `p4` at `(0, 1)`. A square is counted when `p3` and
    /// `p4` are on the map and are both trees.
    ///
    /// Restricting `p2` to the open quadrant means that every tilted square is found
    /// from exactly one of its edges. It also means that grid-aligned squares, which
    /// have `dx == 0` or `dy == 0`, are excluded.
    ///
    /// - Parameters:
    ///   - point: The tree to use as the start of the edge.
    ///   - grid: The map of the forest.
    /// - Returns: The number of tilted squares anchored on `point`.
    /// - Complexity: O(R * C), as it visits every cell in the quadrant at most once
    ///   with O(1) work for each.
    private func checkForDiamonds(for point: Point, grid: Grid<String>) -> Int {
        var count = 0
        // There must be at least one row and column below and to the right
        guard Point(point.x+1, point.y+1).isValid(max: grid.bottomRight) else { return 0 }
        for y in (point.y+1..<grid.rows) {
            for x in (point.x+1..<grid.columns) {
                let p2 = Point(x,y)
                // Process only trees
                guard grid[p2] == "#" else { continue }
                let dx = p2.x - point.x
                let dy = p2.y - point.y

                // Rotate the edge vector by 90 degrees to find the third corner
                let p3 = Point(p2.x - dy, p2.y + dx)
                guard p3.isValid(max: grid.bottomRight), grid[p3] == "#" else { continue }

                // The fourth corner closes the square back to the start
                let p4 = Point(p3.x - dx, p3.y - dy)
                guard p4.isValid(max: grid.bottomRight), grid[p4] == "#" else { continue }
                count += 1
            }
        }

        return count
    }

    /// Finds the next tree from a point, moving in a single direction.
    ///
    /// The starting point itself is not considered.
    ///
    /// - Parameters:
    ///   - direction: The direction to move in.
    ///   - from: The point to start from.
    ///   - grid: The map of the forest.
    /// - Returns: The first tree found, or `nil` if the edge of the map is reached first.
    /// - Complexity: O(max(R, C)) in the worst case, as it may walk across a whole row
    ///   or column.
    private func findNextTree(direction: Direction, from: Point, grid: Grid<String>) -> Point? {
        var point = from

        while point.isValid(max: grid.bottomRight) {
            switch direction {
                case .right: point = point.right()
                case .left: point = point.left()
                case .up: point = point.up()
                case .down: point = point.down()
            }
            if point.isValid(max: grid.bottomRight), grid[point] == "#" {
                return point
            }
        }

        return nil
    }
}
