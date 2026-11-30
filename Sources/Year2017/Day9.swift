/// Day 9: Stream Processing.
///
/// The input is a stream of nested `{}` groups containing `<...>` garbage, where a `!` cancels the
/// character after it. Part 1 scores each group by how deeply it is nested and totals the scores,
/// and part 2 counts the characters inside garbage. A single pass over the stream gives both.
public struct Day9 {
    public init() {}

    /// Part 1: the total score of all groups, where a group's score is its nesting depth.
    public func part1(_ input: String) -> Int {
        process(input).score
    }

    /// Part 2: the number of non-cancelled characters inside garbage (not counting the `<` and `>`).
    public func part2(_ input: String) -> Int {
        process(input).garbage
    }

    /// Reads the stream one character at a time as a small state machine.
    ///
    /// Outside garbage, `{` goes one level deeper (scoring that depth) and `}` comes back out.
    /// Inside garbage everything is ignored apart from the closing `>`. In both states `!`
    /// cancels the next character, so it is simply skipped.
    private func process(_ input: String) -> (score: Int, garbage: Int) {
        var score = 0
        var garbage = 0
        var depth = 0
        var inGarbage = false
        var skipNext = false

        for character in input {
            if skipNext {
                skipNext = false
            } else if character == "!" {
                skipNext = true
            } else if inGarbage {
                if character == ">" {
                    inGarbage = false
                } else {
                    garbage += 1
                }
            } else {
                switch character {
                case "{":
                    depth += 1
                    score += depth
                case "}": depth -= 1
                case "<": inGarbage = true
                default: break
                }
            }
        }

        return (score, garbage)
    }
}
