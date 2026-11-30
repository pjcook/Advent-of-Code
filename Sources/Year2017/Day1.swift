/// Day 1: Inverse Captcha.
///
/// The input is a circular list of digits. The captcha is the sum of every digit that equals the
/// digit a fixed number of steps ahead of it (wrapping round the end of the list). Part 1 looks at
/// the next digit and part 2 looks halfway round the list, so both are the same calculation with a
/// different offset.
public struct Day1 {
    public init() {}

    /// Part 1: sum the digits that match the digit immediately after them.
    public func part1(_ input: [Int]) -> Int {
        captcha(input, offset: 1)
    }

    /// Part 2: sum the digits that match the digit halfway round the circular list.
    public func part2(_ input: [Int]) -> Int {
        captcha(input, offset: input.count / 2)
    }

    /// Sums every digit that equals the digit `offset` places further on, wrapping around the end.
    private func captcha(_ input: [Int], offset: Int) -> Int {
        input.indices.reduce(0) { total, index in
            let partner = input[(index + offset) % input.count]
            return input[index] == partner ? total + partner : total
        }
    }
}
