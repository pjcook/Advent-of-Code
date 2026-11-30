import StandardLibraries

/// Day 1: No Time for a Taxicab.
///
/// A list of "turn then walk" instructions leads from the start to the Easter Bunny HQ. Following
/// the instructions is a simple simulation: keep a position and a heading, rotate the heading for
/// each turn and then step forward. The answer is always a taxicab (Manhattan) distance.
public struct Day1 {
    public init() {}

    /// Part 1: the Manhattan distance from the start to where the instructions end.
    public func part1(_ input: String) -> Int {
        var point = Point.zero
        var direction = Direction.up

        for move in parse(input) {
            direction = move.turn.apply(to: direction)
            point = point.add(direction: direction, distance: move.distance)
        }

        return point.manhattanDistance(to: .zero)
    }

    /// Part 2: the Manhattan distance to the first location visited twice.
    ///
    /// Moves are walked one block at a time rather than in one jump, because the path can cross
    /// itself part-way along a leg. The first block that is already in the visited set is the
    /// answer.
    public func part2(_ input: String) -> Int {
        var point = Point.zero
        var direction = Direction.up
        var visited: Set<Point> = [.zero]

        for move in parse(input) {
            direction = move.turn.apply(to: direction)
            for _ in 0..<move.distance {
                point = point.moved(direction)
                if !visited.insert(point).inserted {
                    return point.manhattanDistance(to: .zero)
                }
            }
        }

        return -1
    }

    /// Which way to turn before walking.
    enum Turn: Character {
        case left = "L"
        case right = "R"

        func apply(to direction: Direction) -> Direction {
            self == .right ? direction.rotateRight() : direction.rotateLeft()
        }
    }

    /// One instruction: turn, then walk `distance` blocks.
    struct Move: Hashable {
        let turn: Turn
        let distance: Int
    }
}

extension Day1 {
    /// Reads a comma-separated list such as `R5, L5, R5, R3` into moves.
    func parse(_ input: String) -> [Move] {
        input.split(separator: ", ").compactMap { component in
            guard let first = component.first,
                  let turn = Turn(rawValue: first),
                  let distance = Int(component.dropFirst()) else { return nil }
            return Move(turn: turn, distance: distance)
        }
    }
}
