import StandardLibraries

/// Day 6: Probably a Fire Hazard.
///
/// A 1000×1000 grid of lights is changed by instructions such as `turn on 0,0 through 999,999`.
/// Both parts run the same instructions; they only differ in what "turn on", "turn off" and
/// "toggle" do to a light, so the shared work lives in `run(_:rules:)`.
public struct Day6 {
    public init() {}

    /// The width and height of the light grid.
    private static let size = 1000

    private static let regex = try! RegularExpression(
        pattern: #"^(turn on|turn off|toggle) (\d+),(\d+) through (\d+),(\d+)$"#
    )

    /// The three actions an instruction can ask for.
    public enum Action: String {
        case turnOn = "turn on"
        case turnOff = "turn off"
        case toggle
    }

    /// One parsed instruction: an action applied to every light in the inclusive rectangle
    /// from `start` to `end`.
    public struct Instruction {
        public let action: Action
        public let start: Point
        public let end: Point
    }

    /// Parses lines such as `turn off 499,499 through 500,500`.
    ///
    /// - Throws: If a line doesn't match the expected format.
    public func parse(_ input: [String]) throws -> [Instruction] {
        try input.filter { !$0.isEmpty }.map { line in
            let match = try Self.regex.match(line)
            guard let action = Action(rawValue: try match.string(at: 0)) else {
                throw RegularExpression.NoMatch(input: line)
            }
            return Instruction(
                action: action,
                start: Point(try match.integer(at: 1), try match.integer(at: 2)),
                end: Point(try match.integer(at: 3), try match.integer(at: 4))
            )
        }
    }

    /// Part 1: how many lights are lit?
    ///
    /// Each light is simply on or off, stored as `1` or `0`. "Turn on" sets it to 1,
    /// "turn off" sets it to 0, and "toggle" flips it.
    public func part1(_ input: [String]) throws -> Int {
        try run(parse(input)) { action, light in
            switch action {
            case .turnOn: return 1
            case .turnOff: return 0
            case .toggle: return 1 - light
            }
        }
    }

    /// Part 2: what is the total brightness?
    ///
    /// Each light now has a brightness that starts at 0 and never goes below it.
    /// "Turn on" adds 1, "turn off" removes 1 (stopping at 0) and "toggle" adds 2.
    public func part2(_ input: [String]) throws -> Int {
        try run(parse(input)) { action, light in
            switch action {
            case .turnOn: return light + 1
            case .turnOff: return max(0, light - 1)
            case .toggle: return light + 2
            }
        }
    }

    /// Applies every instruction to a fresh grid and returns the sum of all light values.
    ///
    /// The grid is a flat array indexed by `y * size + x`, which is far quicker than a dictionary
    /// keyed by `Point` when about a million lights are touched many times.
    ///
    /// - Parameter rule: Returns a light's new value given the action and its current value.
    private func run(_ instructions: [Instruction], rule: (Action, Int) -> Int) -> Int {
        var lights = [Int](repeating: 0, count: Self.size * Self.size)

        for instruction in instructions {
            for y in instruction.start.y...instruction.end.y {
                for x in instruction.start.x...instruction.end.x {
                    let index = y * Self.size + x
                    lights[index] = rule(instruction.action, lights[index])
                }
            }
        }

        return lights.reduce(0, +)
    }
}
