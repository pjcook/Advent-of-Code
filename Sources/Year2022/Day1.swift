/// Day 1: Calorie Counting.
///
/// The input lists the calories of the food each elf carries, with a blank line between elves.
/// Summing each block gives one total per elf; part 1 wants the largest total and part 2 the sum
/// of the three largest.
public struct Day1 {
    public init() {}

    /// Part 1: the most calories carried by any single elf.
    public func part1(_ input: [String]) -> Int {
        totals(input).max() ?? 0
    }

    /// Part 2: the combined calories of the three elves carrying the most.
    public func part2(_ input: [String]) -> Int {
        totals(input).sorted(by: >).prefix(3).reduce(0, +)
    }

    /// The total calories per elf, in input order.
    ///
    /// A running total is accumulated until a blank line (or the end of the input) closes the
    /// current elf's block.
    private func totals(_ input: [String]) -> [Int] {
        var totals = [Int]()
        var current = 0

        for line in input {
            if line.isEmpty {
                totals.append(current)
                current = 0
            } else if let calories = Int(line) {
                current += calories
            }
        }

        // The input may not end with a blank line.
        if current > 0 {
            totals.append(current)
        }
        return totals
    }
}
