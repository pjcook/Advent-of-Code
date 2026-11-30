import StandardLibraries

/// Day 2: Dive!
///
/// The submarine follows a course of `forward X`, `down X` and `up X` commands. Part 1 treats
/// down/up as changing depth directly; part 2 reinterprets them as changing an "aim", with
/// forward moving along the aim. The answer is the final horizontal position multiplied by depth.
///
/// Three equivalent implementations are provided: parse into `Command`s first (`part1`/`part2`),
/// read the first letter and last digit of each line directly (`part1b`/`part2b`), and match each
/// line with a regular expression (`part1c`/`part2c`).
public struct Day2 {
    public init() {}

    /// A submarine command.
    public enum Command {
        case up(Int)
        case down(Int)
        case forward(Int)
    }

    /// The submarine's state. Part 1 never changes `aim`, and instead treats it as depth.
    private struct Submarine {
        var horizontal = 0
        var depth = 0
        var aim = 0

        var answer: Int { horizontal * depth }
    }

    /// Part 1: `down`/`up` change the depth directly.
    public func part1(_ input: [String]) -> Int {
        var submarine = Submarine()
        for command in parse(input) {
            switch command {
            case let .forward(value): submarine.horizontal += value
            case let .up(value): submarine.depth -= value
            case let .down(value): submarine.depth += value
            }
        }
        return submarine.answer
    }

    /// Part 2: `down`/`up` change the aim, and `forward` also changes depth by `aim * value`.
    public func part2(_ input: [String]) -> Int {
        var submarine = Submarine()
        for command in parse(input) {
            switch command {
            case let .forward(value):
                submarine.horizontal += value
                submarine.depth += value * submarine.aim
            case let .up(value): submarine.aim -= value
            case let .down(value): submarine.aim += value
            }
        }
        return submarine.answer
    }

    /// Parses lines such as `forward 2` into commands.
    ///
    /// Scanning the input shows the number is always a single digit at the end of the line and
    /// that the first letter of each command is unique, so `hasPrefix` is enough (and fastest).
    /// Lines that match no command are ignored.
    public func parse(_ input: [String]) -> [Command] {
        input.compactMap { line in
            guard let last = line.last, let value = last.wholeNumberValue else { return nil }
            if line.hasPrefix("f") {
                return .forward(value)
            } else if line.hasPrefix("u") {
                return .up(value)
            } else if line.hasPrefix("d") {
                return .down(value)
            }
            return nil
        }
    }

    /// Part 1 without a parse step: the answer is calculated as each line is read.
    public func part1b(_ input: [String]) -> Int {
        var submarine = Submarine()
        for line in input {
            guard let value = line.last?.wholeNumberValue else { continue }
            if line.hasPrefix("f") {
                submarine.horizontal += value
            } else if line.hasPrefix("u") {
                submarine.depth -= value
            } else if line.hasPrefix("d") {
                submarine.depth += value
            }
        }
        return submarine.answer
    }

    /// Part 2 without a parse step.
    public func part2b(_ input: [String]) -> Int {
        var submarine = Submarine()
        for line in input {
            guard let value = line.last?.wholeNumberValue else { continue }
            if line.hasPrefix("f") {
                submarine.horizontal += value
                submarine.depth += value * submarine.aim
            } else if line.hasPrefix("u") {
                submarine.aim -= value
            } else if line.hasPrefix("d") {
                submarine.aim += value
            }
        }
        return submarine.answer
    }

    /// Matches `forward 5`, `up 3` or `down 8`, capturing the command word and the amount.
    private static let regex = try! RegularExpression(pattern: #"^(forward|up|down) (\d+)$"#)

    /// Part 1 using a regular expression for each line, which also supports multi-digit values.
    public func part1c(_ input: [String]) throws -> Int {
        var submarine = Submarine()
        for line in input {
            let match = try Self.regex.match(line)
            let value = try match.integer(at: 1)
            switch try match.string(at: 0) {
            case "forward": submarine.horizontal += value
            case "up": submarine.depth -= value
            default: submarine.depth += value
            }
        }
        return submarine.answer
    }

    /// Part 2 using a regular expression for each line.
    public func part2c(_ input: [String]) throws -> Int {
        var submarine = Submarine()
        for line in input {
            let match = try Self.regex.match(line)
            let value = try match.integer(at: 1)
            switch try match.string(at: 0) {
            case "forward":
                submarine.horizontal += value
                submarine.depth += value * submarine.aim
            case "up": submarine.aim -= value
            default: submarine.aim += value
            }
        }
        return submarine.answer
    }
}
