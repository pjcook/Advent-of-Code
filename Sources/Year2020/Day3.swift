/// Day 3: Toboggan Trajectory.
///
/// The input is a map of open squares (`.`) and trees (`#`) whose pattern repeats endlessly to
/// the right. Starting at the top-left, the toboggan follows a fixed slope (some squares right,
/// some down) until it passes the bottom row. The answer is how many trees it hits; part 2
/// multiplies the counts for several slopes (done by the caller).
public struct Day3 {
    public init() {}

    /// A slope: how many squares to move right and down on every step.
    public struct Traversal {
        public init(right: Int, down: Int) {
            self.right = right
            self.down = down
        }

        let right: Int
        let down: Int
    }

    /// Counts the trees hit when following `traversal` from the top-left corner.
    ///
    /// Because the map repeats horizontally, the column is taken modulo the row width instead of
    /// copying the map. Rows are visited at `down` intervals, and the starting square is not counted.
    public func howManyTrees(input: [String], traversal: Traversal) -> Int {
        guard let width = input.first?.count else { return 0 }
        let rows = input.map(Array.init)

        return stride(from: traversal.down, to: rows.count, by: traversal.down)
            .enumerated()
            .count { step, row in
                rows[row][(step + 1) * traversal.right % width] == "#"
            }
    }
}
