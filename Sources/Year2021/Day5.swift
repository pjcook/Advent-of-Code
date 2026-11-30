import StandardLibraries

/// Day 5: Hydrothermal Venture.
///
/// The input is a list of vent lines such as `0,9 -> 5,9`. Part 1 considers only horizontal and
/// vertical lines, part 2 adds 45 degree diagonals. The answer is how many points are covered by at
/// least two lines.
///
/// Two equivalent implementations are provided: `process` counts overlaps in a `Grid`, and
/// `process2` counts them in a dictionary keyed by point.
public struct Day5 {
    public init() {}

    /// Counts the points covered by at least two lines, using a grid of counters.
    ///
    /// The grid is sized from the largest coordinates, and each line adds one to every cell it
    /// passes through.
    public func process(_ input: [String], includeDiagonals: Bool = false) -> Int {
        let lines = parse(input)
        let maxX = lines.reduce(0) { max($0, $1.0.x, $1.1.x) }
        let maxY = lines.reduce(0) { max($0, $1.0.y, $1.1.y) }

        // Coordinates run from 0 to the maximum inclusive, so each row needs `maxX + 1` cells.
        let columns = maxX + 1
        var grid = Grid<Int>(columns: columns, items: Array(repeating: 0, count: columns * (maxY + 1)))

        for line in lines {
            for point in points(on: line, includeDiagonals: includeDiagonals) {
                grid[point] += 1
            }
        }

        return grid.items.count { $0 > 1 }
    }

    /// Counts the points covered by at least two lines, using a dictionary of counters.
    ///
    /// This needs no knowledge of the size of the area.
    public func process2(_ input: [String], includeDiagonals: Bool = false) -> Int {
        var counts = [Point: Int]()

        for line in parse(input) {
            for point in points(on: line, includeDiagonals: includeDiagonals) {
                counts[point, default: 0] += 1
            }
        }

        return counts.values.count { $0 > 1 }
    }

    /// The points covered by a line, from one end to the other inclusive.
    ///
    /// Valid lines are horizontal, vertical or exactly diagonal, so every step moves by the sign
    /// of the difference in each axis (-1, 0 or 1) and takes as many steps as the larger of the
    /// two differences. Diagonal lines are skipped unless `includeDiagonals` is set.
    private func points(on line: (Point, Point), includeDiagonals: Bool) -> [Point] {
        let (start, end) = line
        let difference = end - start
        let isDiagonal = difference.x != 0 && difference.y != 0
        if isDiagonal && !includeDiagonals { return [] }

        let step = Point(difference.x.signum(), difference.y.signum())
        let length = max(abs(difference.x), abs(difference.y))
        return (0...length).map { start + step * $0 }
    }

    /// Parses lines such as `0,9 -> 5,9` into their start and end points.
    public func parse(_ input: [String]) -> [(Point, Point)] {
        input.compactMap { line in
            let numbers = line.split { !$0.isNumber }.compactMap { Int($0) }
            guard numbers.count == 4 else { return nil }
            return (Point(numbers[0], numbers[1]), Point(numbers[2], numbers[3]))
        }
    }
}
