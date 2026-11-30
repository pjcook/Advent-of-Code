/// Day 1: Sonar Sweep.
///
/// The sonar reports a depth measurement every step. Part 1 counts how often a measurement is
/// deeper than the one before; part 2 does the same for the sum of a sliding window of three
/// measurements.
public struct Day1 {
    public init() {}

    /// Part 1: the number of measurements larger than the previous one.
    ///
    /// Pairing each value with its successor (`zip(input, input.dropFirst())`) gives every
    /// adjacent comparison without any index arithmetic.
    public func part1(_ input: [Int]) -> Int {
        increases(in: input, windowSize: 1)
    }

    /// Part 2: the number of three-measurement window sums larger than the previous window sum.
    public func part2(_ input: [Int]) -> Int {
        increases(in: input, windowSize: 3)
    }

    /// Counts how often a sliding-window sum increases.
    ///
    /// Two neighbouring windows of size `n` share all but one measurement, so comparing their sums
    /// is the same as comparing the measurement leaving the window (`input[i - n]`) with the one
    /// entering it (`input[i]`). That means no sums need to be calculated at all, and part 1 is
    /// simply the case where the window size is 1.
    private func increases(in input: [Int], windowSize: Int) -> Int {
        guard input.count > windowSize else { return 0 }
        return zip(input, input.dropFirst(windowSize)).count { $0 < $1 }
    }
}
