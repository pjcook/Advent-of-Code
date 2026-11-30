import StandardLibraries

/// Day 3: Spiral Memory.
///
/// Data squares are laid out in a spiral that starts at square 1 in the centre and winds
/// anti-clockwise outwards. Both parts walk that spiral one square at a time: part 1 finds the
/// position of a given square number, and part 2 fills each square with the sum of its already
/// filled neighbours until a value exceeds the input.
public struct Day3 {
    public init() {}

    /// Part 1: the Manhattan distance from square `input` back to square 1.
    public func part1(_ input: Int) -> Int {
        guard input > 1 else { return 0 }
        return spiral().prefix(input).reduce(Point.zero) { _, point in point }.manhattanDistance(to: .zero)
    }

    /// Part 2: the first value written that is larger than `input`.
    ///
    /// Each square holds the sum of all (up to eight) neighbouring squares that were written
    /// before it. Squares that are not yet filled count as zero, and the centre starts as 1.
    public func part2(_ input: Int) -> Int {
        var values = [Point.zero: 1]

        for point in spiral().dropFirst() {
            let value = point.neighbors(true).reduce(0) { $0 + values[$1, default: 0] }
            if value > input {
                return value
            }
            values[point] = value
        }

        return -1
    }

    /// Every square of the spiral in order, starting at the centre.
    ///
    /// The spiral moves right, up, left, down, and so on, and the length of each straight run
    /// grows by one after every two turns: 1, 1, 2, 2, 3, 3, ...
    private func spiral() -> some Sequence<Point> {
        let directions = [Point(1, 0), Point(0, 1), Point(-1, 0), Point(0, -1)]

        // State: current position, number of turns taken, and steps left in the current run.
        return sequence(state: (position: Point.zero, turns: -1, remaining: 0)) { state in
            let current = state.position
            if state.remaining == 0 {
                state.turns += 1
                state.remaining = state.turns / 2 + 1
            }
            state.remaining -= 1
            state.position = current + directions[state.turns % 4]
            return current
        }
    }
}
