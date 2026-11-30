import StandardLibraries

/// Day 15: Oxygen System.
///
/// A repair droid, controlled by an Intcode program, explores an unknown maze. It is sent a
/// direction (1 north, 2 south, 3 west, 4 east) and replies with 0 (hit a wall, did not move),
/// 1 (moved) or 2 (moved, and found the oxygen system). Part 1 asks for the fewest moves from the
/// start to the oxygen system; part 2 for how long oxygen takes to fill the whole maze.
///
/// The droid maps the maze with a depth-first search. At each position it tries any neighbour it
/// has not yet seen; when all four are known it retraces its steps to the previous position (the
/// droid cannot teleport, so backtracking needs real moves). When it is back at the start with
/// nothing left to try, the whole reachable maze is mapped. Standard breadth-first searches on
/// the finished map then answer both parts.
public final class Day15 {
    /// What is known about a position in the maze.
    private enum Tile {
        case wall, open, oxygen
    }

    private var maze = [Point: Tile]()
    private var droid = Point.zero
    /// The moves from the start to the droid's position, used to retrace its steps.
    private var path = [Direction]()
    /// The move most recently sent, and whether it was a step back along `path`.
    private var attempt = Direction.up
    private var isBacktracking = false
    private var finished = false

    public init() {}

    /// Part 1: the fewest moves from the start to the oxygen system.
    public func part1(_ input: [Int]) -> Int {
        let maze = exploreMaze(input)
        return BreadthFirstSearch.shortestDistance(
            from: .zero,
            isGoal: { maze[$0] == .oxygen },
            neighbours: { Self.openNeighbours(of: $0, in: maze) }
        ) ?? -1
    }

    /// Part 2: the minutes needed for oxygen to reach every open position.
    ///
    /// Oxygen spreads one position per minute in all directions, so the time to fill the maze is
    /// the distance from the oxygen system to the furthest open position.
    public func part2(_ input: [Int]) -> Int {
        let maze = exploreMaze(input)
        guard let oxygen = maze.first(where: { $0.value == .oxygen })?.key else { return -1 }
        let distances = BreadthFirstSearch.distances(from: oxygen) { Self.openNeighbours(of: $0, in: maze) }
        return distances.values.max() ?? 0
    }

    /// The positions next to `point` that the droid has found to be open.
    private static func openNeighbours(of point: Point, in maze: [Point: Tile]) -> [Point] {
        Direction.allCases.map { point.moved($0) }.filter { maze[$0, default: .wall] != .wall }
    }

    /// Runs the droid until it has mapped every reachable position.
    private func exploreMaze(_ program: [Int]) -> [Point: Tile] {
        maze = [.zero: .open]
        droid = .zero
        path = []
        isBacktracking = false
        finished = false

        let computer = Computer(forceWriteMode: false)
        computer.delegate = self
        computer.loadProgram(program)

        while !finished {
            computer.tick()
        }

        return maze
    }
}

extension Day15: ComputerDelegate {
    /// Chooses the droid's next move: somewhere unexplored if possible, otherwise one step back.
    ///
    /// When there is nowhere left to go, the droid sends `99`, which is not a valid direction and
    /// makes the program stop.
    public func readInput(id: Int) -> Int {
        if let unexplored = Direction.allCases.first(where: { maze[droid.moved($0)] == nil }) {
            attempt = unexplored
            isBacktracking = false
        } else if let last = path.last {
            attempt = last.opposite
            isBacktracking = true
        } else {
            return 99
        }

        return attempt.moveCommand
    }

    public func computerFinished(id: Int) {
        finished = true
    }

    /// Records what the droid found at the position it tried to move to.
    public func processOutput(id: Int, value: Int) {
        let target = droid.moved(attempt)

        if value == 0 {
            maze[target] = .wall
            return
        }

        maze[target] = value == 2 ? .oxygen : .open
        droid = target
        if isBacktracking {
            path.removeLast()
        } else {
            path.append(attempt)
        }
    }
}

private extension Direction {
    /// The number the droid's program expects for a move in this direction.
    var moveCommand: Int {
        switch self {
        case .up: 1
        case .down: 2
        case .left: 3
        case .right: 4
        }
    }
}
