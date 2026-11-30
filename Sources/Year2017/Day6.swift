/// Day 6: Memory Reallocation.
///
/// Memory banks are rebalanced repeatedly: the fullest bank (the first one if tied) is emptied and
/// its blocks are dealt out one at a time to the following banks, wrapping round. The process
/// eventually revisits a configuration it has seen before. Part 1 counts the rebalances until that
/// repeat, and part 2 measures the length of the loop between the two visits.
public struct Day6 {
    public init() {}

    /// Part 1: the number of rebalances before a configuration is seen for a second time.
    public func part1(_ input: [Int]) -> Int {
        findLoop(input).steps
    }

    /// Part 2: the number of rebalances in the loop, from the first visit of the repeated
    /// configuration to its second.
    public func part2(_ input: [Int]) -> Int {
        let loop = findLoop(input)
        return loop.steps - loop.firstSeen
    }

    /// Rebalances until a configuration repeats.
    ///
    /// Returns the total number of rebalances done, and the step at which the repeated
    /// configuration was first seen. Remembering the step for each configuration in a dictionary
    /// gives both answers from a single run.
    private func findLoop(_ input: [Int]) -> (steps: Int, firstSeen: Int) {
        var banks = input
        var seen = [[Int]: Int]()
        var steps = 0

        while seen[banks] == nil {
            seen[banks] = steps
            redistribute(&banks)
            steps += 1
        }

        return (steps, seen[banks, default: 0])
    }

    /// Empties the fullest bank and deals its blocks out one by one to the banks after it.
    private func redistribute(_ banks: inout [Int]) {
        guard let largest = banks.max(), largest > 0,
              let start = banks.firstIndex(of: largest) else { return }

        banks[start] = 0
        for offset in 1...largest {
            banks[(start + offset) % banks.count] += 1
        }
    }
}
