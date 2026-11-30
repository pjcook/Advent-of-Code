import StandardLibraries

/// Day 17: Set and Forget.
///
/// A vacuum robot is controlled by an Intcode program that outputs a camera picture of the
/// scaffolding as ASCII. Part 1 finds the places where scaffolds cross; part 2 programs the
/// robot with movement routines so that it visits the whole scaffold, and reports the dust it
/// collects.
public struct Day17 {
    public init() {}

    /// Part 1: the sum of the alignment parameters of the scaffold intersections.
    ///
    /// An intersection is a scaffold square whose four neighbours are all scaffold. Its alignment
    /// parameter is its column multiplied by its row.
    public func part1(_ input: [Int]) -> Int {
        let picture = IntcodeRunner(program: input).run().compactMap { $0.toAscii() }.joined()
        let rows = picture.split(separator: "\n").map(Array.init)

        func isScaffold(_ x: Int, _ y: Int) -> Bool {
            rows.indices.contains(y) && rows[y].indices.contains(x) && rows[y][x] != "."
        }

        var total = 0
        for y in rows.indices {
            for x in rows[y].indices where isScaffold(x, y) {
                if isScaffold(x - 1, y) && isScaffold(x + 1, y) && isScaffold(x, y - 1) && isScaffold(x, y + 1) {
                    total += x * y
                }
            }
        }
        return total
    }

    /// Part 2: the dust collected after running the given movement program.
    ///
    /// `input` must already have its first value changed to 2 to wake the robot. `program` is the
    /// complete text sent to it: the main routine (a sequence of A, B and C), then the A, B and C
    /// movement functions, then `n` or `y` for a live video feed, each on its own line. It was
    /// worked out by hand by finding repeated runs in the path the robot must walk.
    ///
    /// The robot prints the camera picture, then finally one large number (outside the ASCII
    /// range): the dust collected, which is the last value it outputs.
    public func part2(_ input: [Int], program: String) -> Int {
        IntcodeRunner(program: input).run(inputs: program.toAscii(), fallbackInput: 0).last ?? 0
    }
}
