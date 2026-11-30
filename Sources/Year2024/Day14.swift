import StandardLibraries

/// Day 14: Restroom Redoubt.
///
/// Robots move in straight lines at a constant velocity on a board that wraps around at its
/// edges. Part 1 multiplies the robot counts of the four quadrants after 100 seconds, ignoring
/// robots on the middle row and column. Part 2 asks when the robots first arrange themselves
/// into a picture of a Christmas tree.
///
/// The puzzle never says what the tree looks like, so we search for a simple signature of any
/// solid picture: a long unbroken horizontal run of robots, which random positions essentially
/// never produce.
public struct Day14 {
    public init() {}

    /// Part 1: the safety factor, the product of the robot counts in the four quadrants after
    /// `iterations` seconds.
    public func part1(_ input: [String], boardSize: Point, iterations: Int) -> Int {
        let positions = parse(input).map { $0.position(after: iterations, on: boardSize) }
        let halfWidth = boardSize.x / 2
        let halfHeight = boardSize.y / 2
        var quadrants = [Point: Int]()

        for position in positions where position.x != halfWidth && position.y != halfHeight {
            let quadrant = Point(position.x < halfWidth ? 0 : 1, position.y < halfHeight ? 0 : 1)
            quadrants[quadrant, default: 0] += 1
        }

        return [Point(0, 0), Point(1, 0), Point(0, 1), Point(1, 1)]
            .reduce(1) { $0 * quadrants[$1, default: 0] }
    }

    /// Part 2: the number of seconds until the robots form the tree.
    ///
    /// Each second every robot is moved and the set of positions is checked for a run of at least
    /// 31 robots side by side. A run is only tested from robots whose left neighbour is empty, so
    /// each run is examined once.
    public func part2(_ input: [String], boardSize: Point) -> Int {
        let robots = parse(input)
        var seconds = 0

        while true {
            seconds += 1
            let positions = Set(robots.map { $0.position(after: seconds, on: boardSize) })

            let hasLongRun = positions.contains { start in
                !positions.contains(Point(start.x - 1, start.y))
                    && (1...30).allSatisfy { positions.contains(Point(start.x + $0, start.y)) }
            }
            if hasLongRun { return seconds }
        }
    }

    /// A robot's starting position and constant velocity.
    struct Robot: Hashable {
        let point: Point
        let velocity: Point

        /// Where the robot is after `seconds`, wrapping around the board edges.
        ///
        /// Movement is linear, so no step-by-step simulation is needed: take the position
        /// `p + v * seconds` modulo the board size (made non-negative for leftward movement).
        func position(after seconds: Int, on board: Point) -> Point {
            let x = (point.x + velocity.x * seconds) % board.x
            let y = (point.y + velocity.y * seconds) % board.y
            return Point(x < 0 ? x + board.x : x, y < 0 ? y + board.y : y)
        }
    }
}

extension Day14 {
    private static let regex = try! RegularExpression(pattern: #"^p=(-?\d+),(-?\d+) v=(-?\d+),(-?\d+)$"#)

    /// Reads lines such as `p=0,4 v=3,-3`.
    func parse(_ input: [String]) -> [Robot] {
        input.filter { !$0.isEmpty }.compactMap { line in
            guard let match = try? Self.regex.match(line),
                  let px = try? match.integer(at: 0), let py = try? match.integer(at: 1),
                  let vx = try? match.integer(at: 2), let vy = try? match.integer(at: 3) else { return nil }
            return Robot(point: Point(px, py), velocity: Point(vx, vy))
        }
    }
}
