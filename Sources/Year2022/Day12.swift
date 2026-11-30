import StandardLibraries

/// Day 12: Hill Climbing Algorithm.
///
/// The input is a height map (`a` lowest to `z` highest) with a start `S` and an end `E`. You
/// may move to an adjacent square at most one higher than the current one (any amount lower).
/// Part 1 asks for the fewest steps from `S` to `E`; part 2 for the fewest steps from any
/// lowest-level (`a`) square to `E`.
///
/// Every step costs the same, so a breadth-first search gives the shortest path. Part 2 is
/// answered with a single search run backwards from `E` (where the climbing rule is reversed),
/// stopping at the first `a` square found, rather than searching from every `a` square.
public struct Day12 {
    public init() {}

    /// The height used for `E`, one above `z` (26), so `E` can only be entered from a `z` square.
    public let endItem = 27

    /// Part 1: the fewest steps from `S` to `E`, or -1 if `E` can't be reached.
    public func part1(_ input: [String]) -> Int {
        let grid = parse(input, startItem: 0)
        guard let start = grid.items.firstIndex(of: 0).map(grid.point(for:)),
              let end = grid.items.firstIndex(of: endItem).map(grid.point(for:)) else { return -1 }

        return BreadthFirstSearch.shortestDistance(
            from: start,
            isGoal: { $0 == end },
            neighbours: { point in
                point.cardinalNeighbors(max: grid.bottomRight).filter { grid[$0] - grid[point] <= 1 }
            }
        ) ?? -1
    }

    /// Part 2: the fewest steps from any square at the lowest height to `E`, or -1 if none can.
    ///
    /// Searching from `E` with the climbing rule reversed (each step may go down by at most one)
    /// finds the nearest `a` square first.
    public func part2(_ input: [String]) -> Int {
        let grid = parse(input, startItem: 1)
        guard let end = grid.items.firstIndex(of: endItem).map(grid.point(for:)) else { return -1 }

        return BreadthFirstSearch.shortestDistance(
            from: end,
            isGoal: { grid[$0] == 1 },
            neighbours: { point in
                point.cardinalNeighbors(max: grid.bottomRight).filter { grid[$0] - grid[point] >= -1 }
            }
        ) ?? -1
    }

    /// Converts the map into heights: `a`-`z` are 1-26, `S` is `startItem` and `E` is `endItem`.
    ///
    /// Part 1 uses a `startItem` of 0 to tell `S` apart; for part 2 `S` is an ordinary `a` (1).
    public func parse(_ input: [String], startItem: Int) -> Grid<Int> {
        let items = input.flatMap { line in
            line.map { character -> Int in
                switch character {
                case "S": startItem
                case "E": endItem
                default: Int(character.asciiValue ?? 97) - 96
                }
            }
        }
        return Grid(columns: input.first?.count ?? 0, items: items)
    }
}
