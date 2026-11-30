/// Day 9: Encoding Error.
///
/// A stream of numbers uses a "preamble" rule: after the first 25 numbers, each number must be
/// the sum of two different numbers among the 25 before it. Part 1 finds the first number that
/// breaks the rule. Part 2 finds a contiguous run of at least two numbers that sums to that
/// invalid number and returns the sum of the smallest and largest numbers in the run.
public struct Day9 {
    public init() {}

    /// Part 1: the first number that is not a sum of two different values from the previous `step` numbers.
    ///
    /// Returns -1 if every number is valid.
    public func part1(_ input: [Int], step: Int = 25) -> Int {
        guard input.count > step else { return -1 }
        for index in step..<input.count {
            let window = Set(input[index - step..<index])
            if !validate(window, value: input[index]) {
                return input[index]
            }
        }
        return -1
    }

    /// Whether two different members of `input` add up to `value`.
    ///
    /// For each candidate `x` the partner must be `value - x`; a set makes that lookup O(1). The
    /// partner must differ from `x`, because the puzzle requires two *different* numbers.
    public func validate(_ input: Set<Int>, value: Int) -> Bool {
        input.contains { $0 != value - $0 && input.contains(value - $0) }
    }

    /// Part 2: the encryption weakness, i.e. smallest + largest of the contiguous run (two or more
    /// numbers) that sums to `sumsTo`. Returns 0 if there is no such run.
    ///
    /// Starting from every position, numbers are added one at a time until the running sum reaches
    /// or passes the target. Because the puzzle's numbers are all positive, overshooting means no
    /// longer run from this start can work, so the scan stops early and moves to the next start.
    public func part2(_ input: [Int], sumsTo: Int = 257342611) -> Int {
        for start in input.indices {
            var sum = input[start]
            for end in input.indices.dropFirst(start + 1) {
                sum += input[end]
                if sum == sumsTo {
                    let run = input[start...end]
                    return (run.min() ?? 0) + (run.max() ?? 0)
                } else if sum > sumsTo {
                    break
                }
            }
        }
        return 0
    }
}
