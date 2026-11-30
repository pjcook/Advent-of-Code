import StandardLibraries

/// Day 15: Timing is Everything.
///
/// A capsule dropped at time `t` reaches disc number `n` at time `t + n`, and must find that disc
/// at position 0. Each disc therefore imposes a congruence on `t`. Rather than trying every
/// time, the answer is found by sieving: start at time 0 and step by the combined period of the
/// discs already satisfied (their lowest common multiple), so every step keeps them aligned
/// while searching for the next disc to line up.
public struct Day15 {
    public init() {}

    /// Part 1: the first time at which pressing the button drops the capsule through every disc.
    /// (Part 2 is the same puzzle with an extra disc appended to the input.)
    public func part1(_ input: [String]) -> Int {
        let discs = input.compactMap { try? Disc(parsing: $0) }
        var time = 0
        var step = 1

        for disc in discs {
            while !disc.isOpen(at: time) {
                time += step
            }
            step = lowestCommonMultiple(step, disc.positions)
        }

        return time
    }

    /// A disc with `positions` slots which, at time 0, is at slot `position`.
    struct Disc {
        let id: Int
        let positions: Int
        let position: Int

        private static let regex = try! RegularExpression(
            pattern: #"^Disc #(\d+) has (\d+) positions; at time=0, it is at position (\d+)\.$"#
        )

        /// Reads `Disc #1 has 5 positions; at time=0, it is at position 4.`
        init(parsing value: String) throws {
            let match = try Self.regex.match(value)
            id = try match.integer(at: 0)
            positions = try match.integer(at: 1)
            position = try match.integer(at: 2)
        }

        /// Whether a capsule dropped at `time` finds this disc at position 0 when it arrives, `id`
        /// seconds later.
        func isOpen(at time: Int) -> Bool {
            (time + id + position) % positions == 0
        }
    }
}
