import Algorithms
import StandardLibraries

/// Day 21: Scrambled Letters and Hash.
///
/// A password is scrambled by a list of operations (swap, rotate, reverse, move). Part 1 applies
/// them to a password. Part 2 needs the reverse: which password scrambles to a given result.
public struct Day21 {
    public init() {}

    /// Part 1: the result of scrambling `value` with the operations in `input`.
    public func part1(_ input: [String], value: String) -> String {
        scramble(Array(value), with: input.compactMap(Operation.init(rawValue:)))
    }

    /// Part 2: the password that scrambles into `value`.
    ///
    /// Operations such as "rotate based on position of letter" are awkward to undo, so instead of
    /// reversing them this tries every permutation of the letters (only 8! = 40,320 of them),
    /// scrambles each, and returns the one that gives `value`. Scrambling is a bijection, so
    /// exactly one permutation matches and the order of the search does not matter.
    public func part2(_ input: [String], value: String) -> String {
        let operations = input.compactMap(Operation.init(rawValue:))

        for candidate in value.permutations() where scramble(candidate, with: operations) == value {
            return String(candidate)
        }

        return ""
    }

    private func scramble(_ password: [Character], with operations: [Operation]) -> String {
        String(operations.reduce(password) { $1.process(input: $0) })
    }

    /// One scrambling step.
    ///
    /// - `swapPosition(x, y)`: swap the letters at indexes x and y.
    /// - `swapLetter(a, b)`: swap letters a and b wherever they are.
    /// - `rotateLeft(n)` / `rotateRight(n)`: rotate the whole password n steps.
    /// - `rotateBasedOnPosition(a)`: rotate right once, plus the index of letter a, plus once more
    ///   if that index was at least 4.
    /// - `reversePositions(x, y)`: reverse the span from index x to y inclusive.
    /// - `movePosition(x, y)`: remove the letter at x and re-insert it so it ends up at index y.
    enum Operation {
        case swapPosition(Int, Int)
        case swapLetter(Character, Character)
        case rotateLeft(Int)
        case rotateRight(Int)
        case rotateBasedOnPosition(Character)
        case reversePositions(Int, Int)
        case movePosition(Int, Int)

        func process(input: [Character]) -> [Character] {
            var output = input
            switch self {
            case let .swapPosition(x, y):
                output.swapAt(x, y)

            case let .swapLetter(a, b):
                if let x = input.firstIndex(of: a), let y = input.firstIndex(of: b) {
                    output.swapAt(x, y)
                }

            case let .rotateLeft(steps):
                output = Operation.rotated(input, right: -steps)

            case let .rotateRight(steps):
                output = Operation.rotated(input, right: steps)

            case let .rotateBasedOnPosition(a):
                if let index = input.firstIndex(of: a) {
                    output = Operation.rotated(input, right: 1 + index + (index >= 4 ? 1 : 0))
                }

            case let .reversePositions(x, y):
                output[x...y].reverse()

            case let .movePosition(x, y):
                let letter = output.remove(at: x)
                output.insert(letter, at: min(y, output.count))
            }
            return output
        }

        /// Rotates `letters` right by `steps` (left when negative), wrapping around.
        private static func rotated(_ letters: [Character], right steps: Int) -> [Character] {
            guard !letters.isEmpty else { return letters }
            let shift = ((steps % letters.count) + letters.count) % letters.count
            return Array(letters.suffix(shift) + letters.dropLast(shift))
        }

        /// Reads one line of the puzzle input, returning `nil` if it is not recognised.
        init?(rawValue: String) {
            let parts = rawValue.split(separator: " ")
            guard parts.count >= 3 else { return nil }

            switch (parts[0], parts[1]) {
            case ("swap", "letter"):
                guard parts.count == 6, let a = parts[2].first, let b = parts[5].first else { return nil }
                self = .swapLetter(a, b)

            case ("swap", "position"):
                guard parts.count == 6, let x = Int(parts[2]), let y = Int(parts[5]) else { return nil }
                self = .swapPosition(x, y)

            case ("rotate", "right"):
                guard let steps = Int(parts[2]) else { return nil }
                self = .rotateRight(steps)

            case ("rotate", "left"):
                guard let steps = Int(parts[2]) else { return nil }
                self = .rotateLeft(steps)

            case ("rotate", "based"):
                guard parts.count == 7, let letter = parts[6].first else { return nil }
                self = .rotateBasedOnPosition(letter)

            case ("reverse", _):
                guard parts.count == 5, let x = Int(parts[2]), let y = Int(parts[4]) else { return nil }
                self = .reversePositions(x, y)

            case ("move", _):
                guard parts.count == 6, let x = Int(parts[2]), let y = Int(parts[5]) else { return nil }
                self = .movePosition(x, y)

            default:
                return nil
            }
        }
    }
}
