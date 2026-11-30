import StandardLibraries

/// Day 1: Not Quite Lisp.
///
/// Santa follows a string of `(` and `)` characters: `(` goes up one floor and `)` goes down one.
/// The whole puzzle is therefore a running total that starts at zero.
public struct Day1 {
    public init() {}

    /// The floor change caused by one instruction: `+1` for `(`, `-1` for `)`, otherwise `0`.
    ///
    /// Treating every other character (such as a trailing newline) as "no movement" keeps the
    /// parsing forgiving and lets all four solutions below share one definition of a step.
    private func floorChange(for instruction: Character) -> Int {
        switch instruction {
        case "(": return 1
        case ")": return -1
        default: return 0
        }
    }

    /// Part 1: which floor does Santa end up on?
    ///
    /// Adds up the floor change of every instruction in order.
    public func part1(_ input: String) -> Int {
        var floor = 0
        for instruction in input {
            floor += floorChange(for: instruction)
        }
        return floor
    }

    /// Part 1, written as a single `reduce` over the instructions.
    public func part1b(_ input: String) -> Int {
        input.reduce(0) { $0 + floorChange(for: $1) }
    }

    /// Part 2: the 1-based position of the first instruction that sends Santa into the basement
    /// (floor `-1`).
    ///
    /// Tracks the floor as in part 1 and stops as soon as it drops below zero. The instruction
    /// count at that moment is the answer, because positions in the puzzle start from 1.
    /// Returns the total instruction count if Santa never reaches the basement.
    public func part2(_ input: String) -> Int {
        var floor = 0
        var position = 0

        for instruction in input {
            floor += floorChange(for: instruction)
            position += 1
            if floor == -1 { break }
        }

        return position
    }

    /// Part 2 using a `while` loop and index lookup instead of a `for` loop.
    public func part2b(_ input: String) -> Int {
        let instructions = Array(input)
        var floor = 0
        var position = 0

        while position < instructions.count && floor != -1 {
            floor += floorChange(for: instructions[position])
            position += 1
        }

        return position
    }
}
