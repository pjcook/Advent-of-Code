/// Day 10: Syntax Scoring.
///
/// Each line is a string of brackets: `()`, `[]`, `{}` and `<>`. Chunks must close with the
/// matching bracket in the right order, which is exactly what a stack checks. Reading a line,
/// each opening bracket is pushed, and each closing bracket must match the one on top of the stack.
/// - A mismatch makes the line corrupted, and part 1 scores the first illegal character.
/// - Reaching the end of the line with brackets still on the stack makes it incomplete, and part
///   2 scores the closing brackets needed to finish it, which are the stack read from the top.
public struct Day10 {
    public init() {}

    /// The result of checking a line.
    public enum Status: Equatable {
        /// Every bracket is correctly matched.
        case valid
        /// The first character that closes the wrong bracket.
        case invalid(Character)
        /// The brackets still open at the end of the line, from the outermost to the innermost.
        case incomplete([Character])
    }

    /// The closing bracket for each opening bracket.
    private static let closers: [Character: Character] = ["(": ")", "[": "]", "{": "}", "<": ">"]

    /// Part 1: the total syntax error score of the corrupted lines.
    public func part1(_ input: [String]) -> Int {
        let scores: [Character: Int] = [")": 3, "]": 57, "}": 1197, ">": 25137]

        return input.reduce(0) { total, line in
            if case let .invalid(character) = parse(line) {
                return total + scores[character, default: 0]
            }
            return total
        }
    }

    /// Part 2: the middle completion score of the incomplete lines.
    ///
    /// The completion string closes the open brackets innermost first. Its score is built up by
    /// multiplying the running total by 5 and adding the points for each bracket, and the answer
    /// is the median of all the lines' scores.
    public func part2(_ input: [String]) -> Int {
        let points: [Character: Int] = ["(": 1, "[": 2, "{": 3, "<": 4]

        let scores = input.compactMap { line -> Int? in
            guard case let .incomplete(open) = parse(line) else { return nil }
            return open.reversed().reduce(0) { $0 * 5 + points[$1, default: 0] }
        }
        return scores.sorted()[scores.count / 2]
    }

    /// Checks a line of brackets using a stack of the brackets that are currently open.
    public func parse(_ input: String) -> Status {
        var open = [Character]()

        for character in input {
            if Self.closers[character] != nil {
                open.append(character)
            } else if let last = open.last, Self.closers[last] == character {
                open.removeLast()
            } else {
                return .invalid(character)
            }
        }

        return open.isEmpty ? .valid : .incomplete(open)
    }
}
