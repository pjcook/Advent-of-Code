import StandardLibraries

/// Day 3: Lobby.
///
/// Each line is a bank of batteries, one digit of joltage per battery. Turning on exactly `count`
/// batteries gives a joltage made of their digits in order, and the answer is the sum over all
/// banks of the largest joltage possible.
public struct Day3 {
    public init() {}

    /// Part 1: the total of the best two-battery joltage of each bank.
    public func part1(_ input: [String]) -> Int {
        totalJoltage(of: input, batteries: 2)
    }

    /// Part 2: the total of the best twelve-battery joltage of each bank.
    public func part2(_ input: [String]) -> Int {
        totalJoltage(of: input, batteries: 12)
    }

    private func totalJoltage(of input: [String], batteries: Int) -> Int {
        parse(input).reduce(0) { $0 + largestJoltage(of: $1, batteries: batteries) }
    }

    /// The largest number that can be made from `batteries` digits of `bank`, kept in order.
    ///
    /// This is greedy. A bigger leading digit always beats anything that follows, so pick the
    /// largest digit that still leaves enough digits after it to fill the remaining places. Take
    /// the earliest such digit when there is a tie, since that leaves the most choice for later
    /// places. Then repeat for the next place, searching only after the digit just chosen.
    private func largestJoltage(of bank: [Int], batteries: Int) -> Int {
        guard bank.count >= batteries else { return 0 }

        var joltage = 0
        var searchStart = 0

        for remaining in stride(from: batteries, to: 0, by: -1) {
            // The last position a digit can sit in while leaving `remaining - 1` digits after it.
            let lastCandidate = bank.count - remaining
            var best = searchStart

            for index in searchStart...lastCandidate where bank[index] > bank[best] {
                best = index
            }

            joltage = joltage * 10 + bank[best]
            searchStart = best + 1
        }

        return joltage
    }

    /// Converts each line into its digits.
    private func parse(_ input: [String]) -> [[Int]] {
        input.map { $0.compactMap(\.wholeNumberValue) }
    }
}
