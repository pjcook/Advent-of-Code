import StandardLibraries

/// Day 1: Secret Entrance.
///
/// A safe has a dial numbered 0 to 99 that starts at 50, and the input is a list of rotations such
/// as `L68` or `R48`. The dial wraps around in both directions, so the position after a rotation
/// is the old position plus the (signed) amount, modulo 100. Part 1 counts how often a rotation
/// ends on 0, and part 2 counts every click of the dial that lands on 0, including ones in the
/// middle of a rotation.
public struct Day1 {
    public init() {}

    /// A single rotation of the dial.
    public enum Instruction: CustomStringConvertible {
        case left(Int)
        case right(Int)

        /// Reads an instruction such as `L68` or `R48`. Returns `nil` if the line is not one.
        public init?(_ value: String) {
            guard let direction = value.first, let amount = Int(value.dropFirst()) else { return nil }

            switch direction {
                case "L": self = .left(amount)
                case "R": self = .right(amount)
                default: return nil
            }
        }

        public var description: String {
            switch self {
                case let .left(amount): "L\(amount)"
                case let .right(amount): "R\(amount)"
            }
        }

        /// The signed rotation: negative for left (towards lower numbers), positive for right.
        public var amount: Int {
            switch self {
                case let .left(amount): -amount
                case let .right(amount): amount
            }
        }
    }

    private static let dialSize = 100
    private static let startPosition = 50

    /// Part 1: how many rotations leave the dial pointing at 0.
    public func part1(_ input: [String]) -> Int {
        zeroCount(for: input, countingPasses: false)
    }

    /// Part 2: how many times the dial points at 0 at any moment, during or at the end of a rotation.
    public func part2(_ input: [String]) -> Int {
        zeroCount(for: input, countingPasses: true)
    }

    /// Runs every rotation and counts the zeros.
    ///
    /// With `countingPasses` off only the final position of each rotation matters. With it on,
    /// each rotation also scores one for every time the dial clicks past 0 on the way.
    private func zeroCount(for input: [String], countingPasses: Bool) -> Int {
        var dial = Self.startPosition
        var count = 0

        for instruction in input.compactMap(Instruction.init) {
            if countingPasses {
                count += zeroClicks(from: dial, rotating: instruction.amount)
            }

            // Swift's `%` keeps the sign of the dividend, so shift negatives back into 0..<100.
            dial = ((dial + instruction.amount) % Self.dialSize + Self.dialSize) % Self.dialSize

            if !countingPasses, dial == 0 {
                count += 1
            }
        }

        return count
    }

    /// How many clicks of a rotation land on 0, counting the final click.
    ///
    /// Turning right, the dial reaches 0 after `100 - dial` clicks and every 100 after that, which
    /// is the same as the number of times the unwrapped position crosses a multiple of 100.
    /// Turning left is the mirror image: the first 0 is `dial` clicks away (or a full 100 if the
    /// dial already sits on 0, as that starting position is not a new click).
    private func zeroClicks(from dial: Int, rotating amount: Int) -> Int {
        if amount >= 0 {
            return (dial + amount) / Self.dialSize
        }

        let distance = -amount
        let firstZero = dial == 0 ? Self.dialSize : dial
        return distance >= firstZero ? (distance - firstZero) / Self.dialSize + 1 : 0
    }
}
