import StandardLibraries

/// Day 20: Donut Maze.
///
/// The maze is shaped like a donut with letters printed beside the openings in its walls. Two
/// letters beside a `.` form a portal label. Stepping into a labelled opening teleports you to
/// the other opening with the same label (taking one step). `AA` is the start and `ZZ` the
/// exit, and they have no partner.
///
/// Part 1 asks for the fewest steps from `AA` to `ZZ` with plain teleports.
///
/// In part 2 the maze is recursive: each inner portal leads to the outer portal of a copy of the
/// maze one level deeper, and each outer portal leads back up a level. At the top level the outer
/// portals are walls, and at deeper levels `AA` and `ZZ` are walls. The exit is only `ZZ` on the
/// top level (level 0). Part 2 is a shortest path over (position, level).
public struct Day20 {
    public init() {}

    /// A position in the recursive maze.
    private struct State: Hashable {
        let point: Point
        let level: Int
    }

    /// A state paired with the cost of the route to it, for the priority queue.
    private struct Candidate: Hashable {
        let state: State
        let cost: Int
    }

    /// Part 1: the fewest steps from `AA` to `ZZ`.
    ///
    /// Every move, whether to an adjacent open tile or through a portal, costs one step, so a
    /// plain breadth-first search over tiles works.
    public func part1(_ input: [String]) -> Int {
        let maze = Maze(input)
        return BreadthFirstSearch.shortestDistance(
            from: maze.start,
            isGoal: { $0 == maze.end },
            neighbours: { point in
                maze.openNeighbours(of: point) + (maze.partner[point].map { [$0] } ?? [])
            }
        ) ?? -1
    }

    /// Part 2: the fewest steps from `AA` to `ZZ` at the top level of the recursive maze.
    ///
    /// Searching every tile at every level would be wasteful, so the maze is condensed first:
    /// a breadth-first search from each portal tile finds the distance to every other portal
    /// tile reachable without teleporting. The state is then only "which portal tile am I on,
    /// at which level". Moves cost different amounts (a walk between portals, or a one-step
    /// teleport), so this is Dijkstra's algorithm with a priority queue.
    ///
    /// The level is capped at the number of portal pairs: a shortest route never needs to go
    /// deeper, and the cap guarantees the search ends if there is no way through.
    public func part2(_ input: [String]) -> Int {
        let maze = Maze(input)
        let maxLevel = maze.partner.count / 2

        // Walking distances between portal tiles on a single level.
        let walks: [Point: [(to: Point, distance: Int)]] = Dictionary(
            uniqueKeysWithValues: maze.portalTiles.map { portal in
                let distances = BreadthFirstSearch.distances(from: portal) { maze.openNeighbours(of: $0) }
                let reachable = maze.portalTiles.compactMap { other in
                    distances[other].flatMap { $0 > 0 ? (to: other, distance: $0) : nil }
                }
                return (portal, reachable)
            }
        )

        let start = State(point: maze.start, level: 0)
        let goal = State(point: maze.end, level: 0)
        var best = [start: 0]
        let queue = PriorityQueue<Candidate>()
        queue.enqueue(Candidate(state: start, cost: 0), priority: 0)

        while let candidate = queue.dequeue() {
            let state = candidate.state
            guard candidate.cost == best[state] else { continue }
            if state == goal { return candidate.cost }

            func move(to next: State, cost: Int) {
                guard cost < best[next, default: Int.max] else { return }
                best[next] = cost
                queue.enqueue(Candidate(state: next, cost: cost), priority: cost)
            }

            for walk in walks[state.point, default: []] {
                move(to: State(point: walk.to, level: state.level), cost: candidate.cost + walk.distance)
            }

            if let partner = maze.partner[state.point] {
                let level = state.level + (maze.isOuter(state.point) ? -1 : 1)
                if (0...maxLevel).contains(level) {
                    move(to: State(point: partner, level: level), cost: candidate.cost + 1)
                }
            }
        }

        return -1
    }
}

/// The donut maze, read from its text picture.
private struct Maze {
    /// The tiles that can be walked on.
    private var open = Set<Point>()
    /// The label of each opening beside a portal.
    private var labels = [Point: String]()
    /// Whether each portal opening is on the outside edge of the donut.
    private var outer = Set<Point>()
    /// The other end of each portal (not including `AA` and `ZZ`).
    private(set) var partner = [Point: Point]()
    private(set) var start = Point.zero
    private(set) var end = Point.zero

    /// Every tile that is a portal opening, including the start and the exit.
    var portalTiles: [Point] { Array(labels.keys) }

    init(_ lines: [String]) {
        let rows = lines.filter { !$0.isEmpty }.map { Array($0) }
        let width = rows.map(\.count).max() ?? 0
        let height = rows.count

        func character(_ point: Point) -> Character {
            guard rows.indices.contains(point.y), rows[point.y].indices.contains(point.x) else { return " " }
            return rows[point.y][point.x]
        }

        // Find each open tile, and any two-letter label sitting beside it.
        for (y, row) in rows.enumerated() {
            for (x, tile) in row.enumerated() where tile == "." {
                let point = Point(x: x, y: y)
                open.insert(point)

                for direction in Direction.allCases {
                    let near = point.moved(direction)
                    let far = near.moved(direction)
                    guard character(near).isLetter, character(far).isLetter else { continue }

                    // Labels read left to right and top to bottom.
                    let isForwards = direction == .right || direction == .down
                    labels[point] = isForwards ? "\(character(near))\(character(far))" : "\(character(far))\(character(near))"
                    if far.x == 0 || far.y == 0 || far.x == width - 1 || far.y == height - 1 {
                        outer.insert(point)
                    }
                }
            }
        }

        // Pair up the two openings that share a label.
        var firstOpening = [String: Point]()
        for (point, label) in labels {
            switch label {
            case "AA": start = point
            case "ZZ": end = point
            default:
                if let other = firstOpening[label] {
                    partner[point] = other
                    partner[other] = point
                } else {
                    firstOpening[label] = point
                }
            }
        }
    }

    /// The walkable tiles directly next to `point`.
    func openNeighbours(of point: Point) -> [Point] {
        Direction.allCases.map { point.moved($0) }.filter { open.contains($0) }
    }

    /// Whether the portal at `point` is on the outer edge of the donut.
    func isOuter(_ point: Point) -> Bool {
        outer.contains(point)
    }
}
