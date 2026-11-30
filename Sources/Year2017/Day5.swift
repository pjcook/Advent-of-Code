/// Day 5: A Maze of Twisty Trampolines, All Alike.
///
/// Each number is a jump offset. After jumping, the offset that was used is changed, and the
/// puzzle asks how many jumps it takes to leave the list. The two parts differ only in the rule
/// used to change the offset, so both simulate the jumps directly.
public struct Day5 {
    public init() {}

    /// Part 1: every offset increases by 1 after being used.
    public func part1(_ input: [Int]) -> Int {
        stepsToExit(input) { $0 + 1 }
    }

    /// Part 2: offsets of three or more decrease by 1 after being used, otherwise they increase.
    public func part2(_ input: [Int]) -> Int {
        stepsToExit(input) { $0 >= 3 ? $0 - 1 : $0 + 1 }
    }

    /// Counts the jumps needed to leave the list, replacing each offset using `update` after it
    /// has been followed.
    private func stepsToExit(_ input: [Int], update: (Int) -> Int) -> Int {
        var offsets = input
        var position = 0
        var steps = 0

        while offsets.indices.contains(position) {
            let offset = offsets[position]
            offsets[position] = update(offset)
            position += offset
            steps += 1
        }

        return steps
    }
}
