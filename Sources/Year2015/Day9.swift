import StandardLibraries

/// Day 9: All in a Single Night.
///
/// Santa must visit every location exactly once, in any order, and the input gives the distance
/// between each pair. This is the travelling salesman problem, but with so few locations the
/// simplest solution works: try every possible visiting order and take the shortest (part 1) or
/// longest (part 2) total distance.
public struct Day9 {
    public init() {}

    /// Distances between every pair of locations, keyed by an unordered `"A -> B"` style pair.
    private typealias Distances = [String: Int]

    private static let regex = try! RegularExpression(pattern: #"^(\w+) to (\w+) = (\d+)$"#)

    /// Part 1: the length of the shortest route that visits every location once.
    public func part1(_ input: [String]) throws -> Int {
        try routeLengths(for: input).min() ?? -1
    }

    /// Part 2: the length of the longest route that visits every location once.
    public func part2(_ input: [String]) throws -> Int {
        try routeLengths(for: input).max() ?? -1
    }

    /// The total distance of every possible visiting order.
    ///
    /// `forEachOrdering` supplies each permutation of the locations, and the length of a route is
    /// the sum of the distances between consecutive stops.
    private func routeLengths(for input: [String]) throws -> [Int] {
        let (locations, distances) = try parse(input)
        var lengths = [Int]()

        locations.forEachOrdering { route in
            let length = zip(route, route.dropFirst()).reduce(0) { total, leg in
                total + distances[key(leg.0, leg.1), default: 0]
            }
            lengths.append(length)
        }

        return lengths
    }

    /// Reads lines such as `London to Dublin = 464` into the list of locations and a lookup of
    /// the distance between each pair. Roads work both ways, so both directions are stored.
    private func parse(_ input: [String]) throws -> ([String], Distances) {
        var locations = Set<String>()
        var distances = Distances()

        for line in input where !line.isEmpty {
            let match = try Self.regex.match(line)
            let source = try match.string(at: 0)
            let destination = try match.string(at: 1)
            let distance = try match.integer(at: 2)

            locations.insert(source)
            locations.insert(destination)
            distances[key(source, destination)] = distance
            distances[key(destination, source)] = distance
        }

        return (locations.sorted(), distances)
    }

    private func key(_ source: String, _ destination: String) -> String {
        "\(source) -> \(destination)"
    }
}
