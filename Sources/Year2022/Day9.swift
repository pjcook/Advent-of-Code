import StandardLibraries

/// Day 9: Rope Bridge.
///
/// A rope of knots is dragged around by moving its head. Whenever a knot is no longer touching
/// (including diagonally) the knot ahead of it, it steps one square towards it, and the puzzle asks
/// how many distinct squares the last knot visits. Part 1 uses a rope of 2 knots, part 2 a rope
/// of 10. Both are the same simulation with a different rope length.
public struct Day9 {
    public init() {}

    /// Part 1: squares visited by the tail of a 2-knot rope.
    public func part1(_ input: [String]) -> Int {
        tailPositions(input, ropeLength: 2)
    }

    /// Part 2: squares visited by the tail of a 10-knot rope.
    public func part2(_ input: [String]) -> Int {
        tailPositions(input, ropeLength: 10)
    }

    /// Simulates the rope one step at a time and counts the distinct positions of its last knot.
    ///
    /// Each head step is followed down the rope: a knot that has ended up more than one square
    /// (in either axis) from the knot ahead moves one square towards it on each axis that
    /// differs. If a knot does not move, none of the knots behind it can need to.
    private func tailPositions(_ input: [String], ropeLength: Int) -> Int {
        var knots = Array(repeating: Point.zero, count: ropeLength)
        var visited: Set<Point> = [.zero]

        for movement in parse(input) {
            for _ in 0..<movement.value {
                knots[0] = knots[0].moved(movement.direction)
                for index in 1..<ropeLength {
                    guard let next = follow(leader: knots[index - 1], knot: knots[index]) else { break }
                    knots[index] = next
                }
                visited.insert(knots[ropeLength - 1])
            }
        }

        return visited.count
    }

    /// Where `knot` moves to in order to keep up with `leader`, or `nil` if they are still touching.
    private func follow(leader: Point, knot: Point) -> Point? {
        let offset = leader - knot
        guard abs(offset.x) > 1 || abs(offset.y) > 1 else { return nil }
        return Point(knot.x + offset.x.signum(), knot.y + offset.y.signum())
    }

    /// Reads lines such as `R 4` into movements. Malformed lines are skipped.
    public func parse(_ input: [String]) -> [SnakeMove] {
        input.compactMap { line in
            let components = line.split(separator: " ")
            guard components.count == 2,
                  let arrow = components[0].first,
                  let direction = Direction(arrow: arrow),
                  let value = Int(components[1]) else { return nil }
            return SnakeMove(direction: direction, value: value)
        }
    }

    /// A head movement: a direction and the number of squares to move.
    public struct SnakeMove {
        public let direction: Direction
        public let value: Int
    }
}

private extension Int {
    /// -1, 0 or 1 according to the sign of the value.
    func signum() -> Int { self < 0 ? -1 : (self > 0 ? 1 : 0) }
}
