import StandardLibraries

/// Day 11: Hex Ed.
///
/// A child process wandered across a hexagonal grid, and the input lists its steps. The answer is
/// the fewest steps needed to get back to the start, measured at the end (part 1) or at the
/// furthest point (part 2).
///
/// Hex tiles are stored on a "doubled" grid: moving north or south changes `y` by 2, while the
/// four diagonal moves change `x` by 1 and `y` by 1, so every tile has a unique coordinate and
/// all six neighbours are the same distance away.
public struct Day11 {
    public init() {}

    /// Part 1: the number of steps from the starting tile to where the process ended up.
    public func part1(_ input: String) -> Int {
        path(input).last ?? 0
    }

    /// Part 2: the furthest the process ever got from the starting tile, in steps.
    public func part2(_ input: String) -> Int {
        path(input).max() ?? 0
    }

    /// The distance from the start after each step in the input.
    private func path(_ input: String) -> [Int] {
        var position = Point.zero
        return input.split(separator: ",").compactMap { HexDirection(rawValue: String($0)) }.map { step in
            position = step.move(from: position)
            return distance(of: position)
        }
    }

    /// The fewest steps from the origin to `position` on the doubled grid.
    ///
    /// Each diagonal step covers one column, so at least `|x|` steps are needed. Those steps also
    /// move `|x|` rows, and any remaining vertical distance is covered by north/south steps worth
    /// two rows each, hence `(|x| + |y|) / 2` as the other bound.
    private func distance(of position: Point) -> Int {
        let columns = abs(position.x)
        return max(columns, (columns + abs(position.y)) / 2)
    }

    /// The six directions a step can go in.
    enum HexDirection: String {
        case ne, nw, n, s, se, sw

        func move(from currentPosition: Point) -> Point {
            switch self {
            case .n: currentPosition + Point(0, -2)
            case .s: currentPosition + Point(0, 2)
            case .ne: currentPosition + Point(1, -1)
            case .nw: currentPosition + Point(-1, -1)
            case .se: currentPosition + Point(1, 1)
            case .sw: currentPosition + Point(-1, 1)
            }
        }
    }
}
