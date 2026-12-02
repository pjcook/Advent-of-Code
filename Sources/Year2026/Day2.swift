import StandardLibraries

/// Day 2 of Advent of Code 2026.
///
/// Awaiting a solution: this is a placeholder template and both parts currently return `0`.
public final class Day2 {
    public init() {}

    let sequence = Array("roygbv")
    var currentPosition = 0

    /// Part 1: not yet solved.
    public func part1(_ input: String) -> Int {
        var total = 0
        currentPosition = 0
        for instruction in input {
            total += seek(instruction)
        }
        return total
    }

    /// Part 2: not yet solved.
    public func part2(_ input: String) -> Int {
        var total = 0
        let organised = organise(input)
        currentPosition = 0

        for c in Array("rvbgyo") {
            if let count = organised[c] {
                let initialValue = seek(c)
                total += initialValue
                total += (count - 1) * 6
            }
        }

        return total
    }

    // count the number of unique characters for part 2
    private func organise(_ input: String) -> [Character: Int] {
        var output = [Character: Int]()
        for c in input {
            output[c] = output[c, default: 0] + 1
        }
        return output
    }

    // count the distance from the current character to the input character
    private func seek(_ character: Character) -> Int {
        var count = 0
        while true {
            count += 1
            if next() == character {
                break
            }
        }
        return count
    }

    // move to the next character in the sequence wrapping back to the beginning so the sequence is infinite
    private func next() -> Character {
        currentPosition += 1
        if currentPosition >= sequence.count {
            currentPosition = 0
        }
        return sequence[currentPosition]
    }
}
