import StandardLibraries

/// Day 16: Reindeer Maze.
///
/// A reindeer starts at `S` facing east and must reach `E`. Stepping forward costs 1 point and
/// turning 90 degrees costs 1000. Part 1 is the lowest possible score. Part 2 counts every tile
/// that lies on at least one best route.
///
/// The maze is a shortest-path problem over states of (tile, facing), solved with Dijkstra's
/// algorithm. For part 2 the search is also run backwards from the end; a state lies on a best
/// route exactly when its cost from the start plus its cost to the end equals the best score.
public struct Day16 {
    public init() {}

    /// Part 1: the lowest score for a route from `S` to `E`.
    public func part1(_ input: [String]) -> Int {
        let maze = Maze(input)
        let fromStart = costs(in: maze, starting: [State(point: maze.start, direction: .right)], isReversed: false)
        return bestScore(fromStart, maze: maze)
    }

    /// Part 2: the number of tiles on at least one of the best routes.
    ///
    /// The backward search starts at the end facing every direction (arriving from any side is
    /// allowed) and walks the moves in reverse, so `toEnd[state]` is the cost of finishing from
    /// that state.
    public func part2(_ input: [String]) -> Int {
        let maze = Maze(input)
        let fromStart = costs(in: maze, starting: [State(point: maze.start, direction: .right)], isReversed: false)
        let toEnd = costs(in: maze, starting: Direction.allCases.map { State(point: maze.end, direction: $0) }, isReversed: true)
        let best = bestScore(fromStart, maze: maze)

        let tiles = fromStart.compactMap { state, cost in
            toEnd[state].flatMap { cost + $0 == best ? state.point : nil }
        }
        return Set(tiles).count
    }

    /// Part 1 under its alternative name, kept for the tests that call it.
    public func part1b(_ input: [String]) -> Int {
        part1(input)
    }

    /// Part 2 under its alternative name, kept for the tests that call it.
    public func part2b(_ input: [String]) -> Int {
        part2(input)
    }

    /// A tile and the direction the reindeer is facing on it.
    struct State: Hashable {
        let point: Point
        let direction: Direction
    }

    /// A state in the priority queue, together with the cost of reaching it.
    struct Item: Hashable {
        let state: State
        let cost: Int
    }

    /// The maze grid with its start and end tiles located.
    private struct Maze {
        let grid: Grid<String>
        let start: Point
        let end: Point

        init(_ input: [String]) {
            grid = Grid<String>(input)
            start = grid.points(for: "S").first ?? .zero
            end = grid.points(for: "E").first ?? .zero
        }

        func isOpen(_ point: Point) -> Bool {
            point.isValid(max: grid.bottomRight) && grid[point] != "#"
        }
    }

    /// The lowest cost of standing on the end tile facing any direction.
    private func bestScore(_ fromStart: [State: Int], maze: Maze) -> Int {
        Direction.allCases.compactMap { fromStart[State(point: maze.end, direction: $0)] }.min() ?? -1
    }

    /// Dijkstra's algorithm from the `starting` states at cost 0, returning the lowest cost to
    /// every reachable state.
    ///
    /// With `isReversed` the moves are walked backwards: the previous tile is the one behind the
    /// facing direction rather than the one in front. Turning is symmetrical, so it is unchanged.
    private func costs(in maze: Maze, starting: [State], isReversed: Bool) -> [State: Int] {
        let queue = PriorityQueue<Item>()
        var costs = [State: Int]()

        for state in starting {
            queue.enqueue(Item(state: state, cost: 0), priority: 0)
        }

        while let (state, cost) = queue.dequeue().map({ ($0.state, $0.cost) }) {
            // The first time a state comes off the queue is its lowest cost.
            guard costs[state] == nil else { continue }
            costs[state] = cost

            let stepDirection = isReversed ? state.direction.opposite : state.direction
            let next = state.point.moved(stepDirection)
            if maze.isOpen(next) {
                queue.enqueue(Item(state: State(point: next, direction: state.direction), cost: cost + 1), priority: cost + 1)
            }

            for turned in [state.direction.rotateLeft(), state.direction.rotateRight()] {
                queue.enqueue(Item(state: State(point: state.point, direction: turned), cost: cost + 1000), priority: cost + 1000)
            }
        }

        return costs
    }
}
