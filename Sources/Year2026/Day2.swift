import StandardLibraries

/// Day 2 of Advent of Code 2026: Fulminating Farmland.
///
/// A robot walks along an infinite, repeating track of coloured waypoints
/// (`roygbv` repeated forever) starting on the red one. Each character of the
/// puzzle input names the colour of the next waypoint to travel to, and the robot
/// always goes to the *nearest* waypoint of that colour ahead of it. The answer is
/// the total distance travelled.
///
/// Because the track repeats every 6 waypoints, it is never built explicitly. The
/// six colours are stored once in `sequence` and the robot's position is an index
/// into it. The distance between two positions is calculated with modular
/// arithmetic by ``distance(from:to:)``.
///
/// - Part 1 simulates the program exactly as written.
/// - Part 2 rearranges the program to maximise the distance, which turns out to be a
///   greedy problem that can be solved by counting colours rather than simulating
///   every instruction.
///
/// - Note: The type is a `Sendable` struct with no mutable state. The robot's position
///   is a local variable in each part, so a single instance can safely be used from
///   several threads at once.
/// - Note: Characters that are not one of `r`, `o`, `y`, `g`, `b` or `v` (such as a
///   trailing newline) are ignored.
public struct Day2: Sendable {
    public init() {}

    /// The repeating pattern of waypoint colours, in track order.
    /// The robot starts on red, which is index 0.
    private static let sequence = Array("roygbv")

    /// Part 1: the total distance travelled by following the program as given.
    ///
    /// Starts the robot on the red waypoint, then for every instruction looks up the
    /// index of the requested colour, adds the distance from the robot's current index
    /// to it with ``distance(from:to:)`` and moves the robot there.
    ///
    /// For example `obbvb` gives 1 + 3 + 6 + 1 + 5 = 16.
    ///
    /// - Parameter input: The program, one colour letter per character.
    /// - Returns: The total distance the robot travels.
    /// - Complexity: O(n), where n is the length of the input. Each instruction needs
    ///   a lookup in a 6-element array and a constant-time distance calculation.
    ///   Space is O(1).
    public func part1(_ input: String) -> Int {
        var position = 0
        var total = 0
        for instruction in input {
            guard let target = Self.sequence.firstIndex(of: instruction) else { continue }
            total += distance(from: position, to: target)
            position = target
        }
        return total
    }

    /// Part 2: the greatest distance obtainable by rearranging the program.
    ///
    /// The best strategy is greedy: at every step choose the remaining colour that is
    /// furthest ahead. Standing on a waypoint, the furthest colour is the one that
    /// sits immediately *behind* it on the track (distance 5), and the same colour as
    /// the current waypoint is a full lap away (distance 6). So the preferred order of
    /// colours, starting from red, is the track walked backwards: `r v b g y o`.
    ///
    /// That means the rearranged program is simply all the reds, then all the violets,
    /// then all the blues and so on, with any colour that is absent skipped. Its
    /// distance can be calculated without building it:
    ///
    /// 1. Count how many times each colour appears.
    /// 2. Walk the colours in the order `rvbgyo`. For each colour that is present, the
    ///    first instruction costs the distance from the current waypoint to that
    ///    colour (``distance(from:to:)``). Every further instruction of the same colour
    ///    is a full lap, so it costs 6 each: `(count - 1) * 6`.
    ///
    /// For example `rybryb` becomes `rrbbyy` which is 6 + 6 + 4 + 6 + 4 + 6 = 32.
    ///
    /// - Parameter input: The program, one colour letter per character.
    /// - Returns: The maximum total distance over all rearrangements of the program.
    /// - Complexity: O(n) time to count the colours, then O(1) to total them, because
    ///   there are only 6 colours. Space is O(1), as the dictionary never holds more
    ///   than 6 entries for valid input. This avoids the O(n log n) cost of sorting
    ///   the program and the O(n) cost of simulating it.
    public func part2(_ input: String) -> Int {
        let counts = input.reduce(into: [Character: Int]()) { $0[$1, default: 0] += 1 }
        var position = 0
        var total = 0

        for colour in "rvbgyo" {
            guard let count = counts[colour],
                  let target = Self.sequence.firstIndex(of: colour) else { continue }
            total += distance(from: position, to: target)
            total += (count - 1) * 6
            position = target
        }
        return total
    }

    /// The number of steps from one waypoint to the next waypoint of a given colour.
    ///
    /// The robot always moves at least one step, so a `target` equal to `position`
    /// is a full lap (6) rather than 0. The result is `((target - position - 1) mod 6) + 1`,
    /// with `length` added before taking the remainder so the value is never negative.
    ///
    /// - Parameters:
    ///   - position: Index into `sequence` of the waypoint the robot is on.
    ///   - target: Index into `sequence` of the colour to travel to.
    /// - Returns: The distance travelled, between 1 and 6.
    /// - Complexity: O(1).
    private func distance(from position: Int, to target: Int) -> Int {
        let length = Self.sequence.count
        return (target - position - 1 + length) % length + 1
    }
}
