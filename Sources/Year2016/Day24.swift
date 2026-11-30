import Algorithms
import StandardLibraries

/// Day 24: Air Duct Spelunking.
///
/// A robot must visit every numbered location in a maze. This is a travelling salesman problem
/// on at most eight locations, solved in two steps: breadth first search from each location gives
/// the walking distance between every pair, then every visiting order is tried against those
/// distances, which is cheap for so few locations.
public struct Day24 {
    public init() {}

    /// The length of the shortest route that starts at `0` and visits every other number,
    /// returning to `0` at the end when `shouldReturn` is true (part 2).
    public func part1(_ input: [String], shouldReturn: Bool) -> Int {
        let grid = Grid<String>(input)
        let size = Point(grid.columns, grid.rows)
        let locations = (0...9).compactMap { grid.point(for: "\($0)") }
        guard let start = grid.point(for: "0") else { return -1 }

        // distances[a][b] is the walking distance between locations[a] and locations[b].
        let distances = locations.map { origin in
            let reachable = BreadthFirstSearch.distances(from: origin) { point in
                [point.up(), point.down(), point.left(), point.right()].filter {
                    $0.isValid(max: size) && grid[$0] != "#"
                }
            }
            return locations.map { reachable[$0] ?? Int.max }
        }

        guard let startIndex = locations.firstIndex(of: start) else { return -1 }
        let others = locations.indices.filter { $0 != startIndex }
        var shortest = Int.max

        for order in others.permutations() {
            var stops = [startIndex] + order
            if shouldReturn { stops.append(startIndex) }
            let length = zip(stops, stops.dropFirst()).reduce(0) { $0 + distances[$1.0][$1.1] }
            shortest = min(shortest, length)
        }

        return shortest
    }
}
