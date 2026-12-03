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
/// The map is read into a `Grid`, and `Grid.points(for:)` is used once to list every
/// tree in reading order (top to bottom, then left to right). The map is mostly ground,
/// so the searches loop over that list of trees rather than over every cell.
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
/// Let `R` be the number of rows, `C` the number of columns, `n = R * C` the number of
/// cells and `T` the number of trees, so `T <= n`. Building the `Grid` and listing the
/// trees is O(n) time and space. The searches need only O(1) extra space.
///
/// | Part | Time | Dense `N x N` map |
/// |------|------|-------------------|
/// | 1 | O(T * C) | O(N³) |
/// | 2 | O(T²) | O(N⁴) |
///
/// The worst case is a map that is full of trees, where `T = n`. The map in a typical
/// puzzle input is sparse, so `T` is much smaller than `n`, and the bounds checks in
/// each search stop it early. Part 2 is still dominated by ``tiltedSquares(of:in:)``.
public struct Day3 {
    public init() {}

    /// Part 1: the number of grid-aligned squares of trees.
    ///
    /// - Parameter input: The map, one row per string.
    /// - Returns: The number of grid-aligned squares.
    /// - Complexity: O(n) to read the map, then O(T * C) to search it. See
    ///   ``alignedSquares(of:in:)``.
    public func part1(_ input: [String]) -> Int {
        let grid = Grid<String>(input)
        return alignedSquares(of: grid.points(for: "#"), in: grid)
    }

    /// Part 2: the number of squares of trees at any rotation.
    ///
    /// This is the number of grid-aligned squares from ``alignedSquares(of:in:)`` plus
    /// the number of tilted squares from ``tiltedSquares(of:in:)``. The two never
    /// overlap, as a square is either grid-aligned or tilted. The trees are only listed
    /// once and the part 1 search is shared rather than repeated.
    ///
    /// - Parameter input: The map, one row per string.
    /// - Returns: The number of squares, including rotated ones.
    /// - Complexity: O(n) to read the map, then O(T²) to search it. See
    ///   ``tiltedSquares(of:in:)``.
    public func part2(_ input: [String]) -> Int {
        let grid = Grid<String>(input)
        let trees = grid.points(for: "#")
        return alignedSquares(of: trees, in: grid) + tiltedSquares(of: trees, in: grid)
    }

    /// Counts the grid-aligned squares in the forest.
    ///
    /// Each tree is used as the top-left corner. Every other tree to its right on the
    /// same row is a candidate top-right corner. The distance to it, `d`, is the side
    /// length, so the bottom-left corner must be at `(x, y + d)` and the bottom-right
    /// corner at `(x + d, y + d)`. A square is counted when both of those are trees.
    ///
    /// The trees are in reading order, so the trees that follow one in the list and are
    /// on the same row are the ones to its right, in ascending order of `x`. `d` only
    /// grows along the row, so as soon as `y + d` falls off the bottom of the map no
    /// later tree can work either, and the loop stops.
    ///
    /// - Parameters:
    ///   - trees: The position of every tree, in reading order.
    ///   - grid: The map of the forest.
    /// - Returns: The number of grid-aligned squares.
    /// - Complexity: O(T * C). Each tree is paired with at most the other trees on its
    ///   row, and each pair needs two O(1) lookups.
    private func alignedSquares(of trees: [Point], in grid: Grid<String>) -> Int {
        var count = 0

        for (index, topLeft) in trees.enumerated() {
            for topRight in trees[(index + 1)...] {
                // Once the row ends the rest of the trees are on later rows
                guard topRight.y == topLeft.y else { break }

                let side = topRight.x - topLeft.x
                let bottom = topLeft.y + side

                // Every later tree is further away, so would also be off the map
                guard bottom < grid.rows else { break }

                if isTree(Point(topLeft.x, bottom), in: grid), isTree(Point(topRight.x, bottom), in: grid) {
                    count += 1
                }
            }
        }

        return count
    }

    /// Counts the tilted squares in the forest.
    ///
    /// Takes each tree as `p1`, and pairs it with every tree `p2` after it in reading
    /// order that is strictly below and to the right of it. The edge `p1 -> p2` has the
    /// vector `(dx, dy)` with `dx > 0` and `dy > 0`. Rotating that vector by 90° gives
    /// `(-dy, dx)`, which locates the other two corners:
    ///
    /// ```
    /// p1 = tree
    /// p2 = p1 + (dx, dy)
    /// p3 = p2 + (-dy, dx)
    /// p4 = p1 + (-dy, dx)
    /// ```
    ///
    /// For example, with `p1` at `(2, 0)` and `p2` at `(3, 2)`, we get `dx = 1` and
    /// `dy = 2`, `p3` at `(1, 3)` and `p4` at `(0, 1)`. A square is counted when `p3` and
    /// `p4` are both trees.
    ///
    /// Restricting `p2` to the open quadrant means that every tilted square is found
    /// from exactly one of its edges. It also means that grid-aligned squares, which
    /// have `dx == 0` or `dy == 0`, are excluded.
    ///
    /// The search is cut short using the bounds of the map. `p4.x = p1.x - dy` must not
    /// be negative, so `dy <= p1.x`. The trees are in ascending row order, so once `dy`
    /// is too big every later tree is too. Positions that are off the map are rejected
    /// by ``isTree(_:in:)`` before any lookup.
    ///
    /// - Parameters:
    ///   - trees: The position of every tree, in reading order.
    ///   - grid: The map of the forest.
    /// - Returns: The number of tilted squares.
    /// - Complexity: O(T²) in the worst case, as each tree is paired with the trees after
    ///   it using two O(1) lookups. The bounds above mean that many pairs in a sparse
    ///   map are skipped without any lookup.
    private func tiltedSquares(of trees: [Point], in grid: Grid<String>) -> Int {
        var count = 0

        for (index, p1) in trees.enumerated() {
            for p2 in trees[(index + 1)...] {
                let dy = p2.y - p1.y

                // p4 would be left of the map, and so would the p4 of every later tree
                guard dy <= p1.x else { break }

                // The edge must point down and to the right to count each square only once
                let dx = p2.x - p1.x
                guard dy > 0, dx > 0 else { continue }

                // Rotate the edge by 90 degrees to find the other two corners
                let p4 = Point(p1.x - dy, p1.y + dx)
                let p3 = Point(p2.x - dy, p2.y + dx)
                guard isTree(p4, in: grid), isTree(p3, in: grid) else { continue }
                count += 1
            }
        }

        return count
    }

    /// Whether there is a tree at `point`.
    ///
    /// - Returns: `true` for a tree, and `false` for ground or for a point that is
    ///   outside the map, so callers don't need to check the bounds first.
    /// - Complexity: O(1).
    private func isTree(_ point: Point, in grid: Grid<String>) -> Bool {
        point.isValid(max: grid.bottomRight) && grid[point] == "#"
    }
}
