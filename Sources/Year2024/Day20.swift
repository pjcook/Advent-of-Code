import StandardLibraries

/// Day 20: Race Condition.
///
/// A racetrack maze has exactly one honest route from `S` to `E`. A program may "cheat" once,
/// passing through walls for a limited time before it must be back on the track. We count the
/// cheats that save at least a given number of picoseconds. Part 1 allows cheats lasting up to 2
/// steps; part 2 allows up to 20.
///
/// Every cheat jumps from one track cell to another, covering their Manhattan distance in that many
/// steps (walls can be crossed freely while cheating). If the honest route reaches the second cell
/// `n` steps after the first, the cheat saves `n - distance`. So we measure each track cell's
/// distance along the route, then compare every cell with each other cell within reach.
public struct Day20 {
    public init() {}

    /// Part 1: the number of cheats of at most 2 steps that save at least `savingAtLeast`.
    public func part1(_ input: [String], savingAtLeast: Int) -> Int {
        cheatCount(input, maxCheat: 2, savingAtLeast: savingAtLeast)
    }

    /// Part 2: the number of cheats of at most 20 steps that save at least `savingAtLeast`.
    public func part2(_ input: [String], savingAtLeast: Int) -> Int {
        cheatCount(input, maxCheat: 20, savingAtLeast: savingAtLeast)
    }

    /// Counts the pairs of route cells connected by a cheat of at most `maxCheat` steps that saves
    /// `savingAtLeast` or more.
    ///
    /// Breadth-first searches from both ends give each cell's distance from the start and to the
    /// end; the cells on the honest route are those where the two add up to the whole route.
    private func cheatCount(_ input: [String], maxCheat: Int, savingAtLeast: Int) -> Int {
        let grid = Grid<String>(input)
        guard let start = grid.points(for: "S").first, let end = grid.points(for: "E").first else { return 0 }

        let neighbours = { (point: Point) in
            point.cardinalNeighbors(max: grid.bottomRight).filter { grid[$0] != "#" }
        }
        let fromStart = BreadthFirstSearch.distances(from: start, neighbours: neighbours)
        let toEnd = BreadthFirstSearch.distances(from: end, neighbours: neighbours)
        guard let routeLength = fromStart[end] else { return 0 }

        let route = fromStart.filter { point, distance in toEnd[point] == routeLength - distance }
        let offsets = cheatOffsets(maxCheat)
        var result = 0

        for (point, distance) in route {
            for offset in offsets {
                guard let target = route[point + offset] else { continue }
                if target - distance - offset.manhattanDistance >= savingAtLeast {
                    result += 1
                }
            }
        }

        return result
    }

    /// Every displacement reachable in at most `maxCheat` steps, excluding no movement at all.
    private func cheatOffsets(_ maxCheat: Int) -> [Point] {
        var offsets = [Point]()

        for x in -maxCheat...maxCheat {
            for y in -maxCheat...maxCheat {
                let offset = Point(x, y)
                if offset != .zero, offset.manhattanDistance <= maxCheat {
                    offsets.append(offset)
                }
            }
        }

        return offsets
    }
}
