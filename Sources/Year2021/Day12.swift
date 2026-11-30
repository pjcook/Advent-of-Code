/// Day 12: Passage Pathing.
///
/// The input lists the connections between caves. Big caves (uppercase) can be visited any number
/// of times and small caves (lowercase) only once, and the aim is to count the distinct paths from
/// `start` to `end`. In part 2 a single small cave may be visited twice, but `start` and `end`
/// still only once.
///
/// This is a depth-first search that extends a path through every connection in turn, tracking
/// the set of small caves already visited on the current path and whether the one allowed
/// revisit has been used.
public struct Day12 {
    public init() {}

    /// For each cave, the caves it connects to.
    public typealias Elements = [String: [String]]

    /// Part 1: the number of paths visiting small caves at most once.
    public func part1(_ input: [String]) -> Int {
        countPaths(parse(input), canRevisitSmallCave: false)
    }

    /// Part 2: the number of paths visiting one small cave at most twice and the others at most once.
    public func part2(_ input: [String]) -> Int {
        countPaths(parse(input), canRevisitSmallCave: true)
    }

    /// The same count as `part1` (or `part2` when `allowRepeat` is set).
    public func solution2(_ input: [String], allowRepeat: Bool = false) -> Int {
        countPaths(parse(input), canRevisitSmallCave: allowRepeat)
    }

    /// Counts the paths from `start` to `end`.
    private func countPaths(_ caves: Elements, canRevisitSmallCave: Bool) -> Int {
        countPaths(from: "start", caves: caves, visitedSmall: ["start"], canRevisitSmallCave: canRevisitSmallCave)
    }

    /// Counts the ways to finish a path that is currently at `cave`.
    ///
    /// - Parameters:
    ///   - visitedSmall: The small caves already on this path.
    ///   - canRevisitSmallCave: Whether the one permitted second visit to a small cave is still
    ///     available. Using it makes this `false` for the rest of that path.
    private func countPaths(
        from cave: String,
        caves: Elements,
        visitedSmall: Set<String>,
        canRevisitSmallCave: Bool
    ) -> Int {
        var total = 0

        for next in caves[cave, default: []] {
            if next == "end" {
                total += 1
            } else if next == "start" {
                continue
            } else if isSmall(next) {
                if !visitedSmall.contains(next) {
                    total += countPaths(
                        from: next,
                        caves: caves,
                        visitedSmall: visitedSmall.union([next]),
                        canRevisitSmallCave: canRevisitSmallCave
                    )
                } else if canRevisitSmallCave {
                    total += countPaths(from: next, caves: caves, visitedSmall: visitedSmall, canRevisitSmallCave: false)
                }
            } else {
                total += countPaths(
                    from: next,
                    caves: caves,
                    visitedSmall: visitedSmall,
                    canRevisitSmallCave: canRevisitSmallCave
                )
            }
        }

        return total
    }

    private func isSmall(_ cave: String) -> Bool {
        cave == cave.lowercased()
    }

    /// Parses lines such as `start-A` into a lookup of the caves each cave connects to. Passages
    /// work in both directions, so both are stored.
    public func parse(_ input: [String]) -> Elements {
        var connections = Elements()
        for line in input {
            let split = line.split(separator: "-")
            guard split.count == 2 else { continue }
            connections[String(split[0]), default: []].append(String(split[1]))
            connections[String(split[1]), default: []].append(String(split[0]))
        }
        return connections
    }

    /// The same as `parse` but using `components(separatedBy:)`, which is about 10 times slower
    /// than `split(separator:)`.
    public func parse_slow(_ input: [String]) -> Elements {
        var connections = Elements()
        for line in input {
            let split = line.components(separatedBy: "-")
            guard split.count == 2 else { continue }
            connections[split[0], default: []].append(split[1])
            connections[split[1], default: []].append(split[0])
        }
        return connections
    }
}
