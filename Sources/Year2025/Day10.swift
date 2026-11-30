import StandardLibraries

/// Day 10: Factory.
///
/// Each line describes a machine, such as `[.##.] (3) (1,3) (2,3) {3,5,4,7}`: the target pattern
/// of its indicator lights, the wiring of its buttons (which lights or counters each one affects)
/// and the joltage each counter must reach.
///
/// Part 1 is a shortest path problem. Every button toggles a fixed set of lights, so a state is
/// the pattern of lights and the fewest presses to reach the target comes from a breadth first
/// search. Part 2 is solved in ``Day10part2``.
public struct Day10 {
    public init() {}

    /// Part 1: the fewest button presses needed to light every machine's target pattern, added up.
    public func part1(_ input: [String]) -> Int {
        parse(input).compactMap(fewestPressesForLights).reduce(0, +)
    }

    /// Part 2: the fewest presses needed to reach every machine's joltage levels, added up.
    public func part2(_ input: [String]) -> Int {
        Day10part2().solve(input)
    }

    /// One machine from the puzzle input.
    struct Machine {
        /// The target light pattern as a bit mask, with bit `n` set when light `n` is on.
        let lightTarget: Int
        /// For each button, the indexes of the lights and counters it affects.
        let buttons: [[Int]]
        /// The required value of each joltage counter.
        let joltage: [Int]

        /// Reads a line such as `[.##.] (3) (1,3) {3,5,4,7}`.
        init?(_ line: String) {
            let parts = line.split(separator: " ")
            guard parts.count >= 3, let lights = parts.first, let counters = parts.last else { return nil }

            lightTarget = lights.dropFirst().dropLast().enumerated().reduce(0) { mask, light in
                light.element == "#" ? mask | (1 << light.offset) : mask
            }
            buttons = parts.dropFirst().dropLast().map(Machine.numbers)
            joltage = Machine.numbers(counters)
        }

        /// The comma separated numbers inside a bracketed group such as `(1,3)` or `{3,5,4,7}`.
        private static func numbers(_ group: Substring) -> [Int] {
            group.dropFirst().dropLast().split(separator: ",").compactMap { Int($0) }
        }

        /// Each button as a bit mask of the lights it toggles.
        var buttonMasks: [Int] {
            buttons.map { $0.reduce(0) { $0 | (1 << $1) } }
        }
    }

    /// The fewest presses that turn all lights on in the target pattern, or `nil` if impossible.
    ///
    /// Pressing a button flips its lights, which is an exclusive-or of the state with the
    /// button's mask. The search starts with every light off.
    private func fewestPressesForLights(_ machine: Machine) -> Int? {
        let masks = machine.buttonMasks
        return BreadthFirstSearch.shortestDistance(
            from: 0,
            isGoal: { $0 == machine.lightTarget },
            neighbours: { state in masks.map { state ^ $0 } }
        )
    }

    private func parse(_ input: [String]) -> [Machine] {
        input.compactMap(Machine.init)
    }
}
