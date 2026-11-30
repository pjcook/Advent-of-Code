import StandardLibraries

/// Day 15: Warehouse Woes.
///
/// A robot pushes boxes around a walled warehouse by following a list of arrow moves. Part 1 uses
/// the warehouse as given, where every box is a single `O`. Part 2 doubles the width of the
/// warehouse, so each box becomes a `[]` pair and a vertical push can move a whole tree of boxes
/// that overlap by half a cell. The answer is the sum of the boxes' GPS coordinates
/// (`100 * row + column` of the box's left edge).
///
/// Both parts share one push routine: from the cell in front of the robot, collect every box cell
/// that would be shoved, giving up if any of them would hit a wall. If none does, the whole
/// collection moves one step together.
public struct Day15 {
    public init() {}

    /// Part 1: the sum of the GPS coordinates of the boxes after the robot's moves.
    public func part1(_ input: [String]) -> Int {
        gpsSum(input, expandWarehouse: false, box: "O")
    }

    /// Part 2: the sum of the GPS coordinates of the wide boxes after the robot's moves.
    public func part2(_ input: [String]) -> Int {
        gpsSum(input, expandWarehouse: true, box: "[")
    }
}

extension Day15 {
    /// Runs every move and sums the GPS coordinate of each cell holding the `box` character
    /// (the left half for wide boxes).
    private func gpsSum(_ input: [String], expandWarehouse: Bool, box: String) -> Int {
        var (grid, movements) = parse(input, expandWarehouse: expandWarehouse)
        guard let start = grid.items.firstIndex(of: "@") else { return 0 }

        // The robot is tracked separately, so the map itself only holds the floor.
        var robot = grid.point(for: start)
        grid[robot] = "."

        for movement in movements {
            move(robot: &robot, direction: movement, grid: &grid)
        }

        return grid.points(for: box).reduce(0) { $0 + 100 * $1.y + $1.x }
    }

    /// Moves the robot one step, pushing any boxes in the way, unless a wall blocks the push.
    ///
    /// Starting at the cell in front of the robot, a queue finds every box cell that must move:
    /// each box cell pushes whatever is in front of it, and a wide box also pushes through its
    /// other half (the `[` and `]` always travel together). Reaching a wall means nothing moves.
    /// Otherwise every collected cell is lifted off the map and put back one step further on.
    func move(robot: inout Point, direction: Direction, grid: inout Grid<String>) {
        let step = direction.point
        var pushed = [Point]()
        var seen = Set<Point>()
        var frontier: Queue<Point> = [robot + step]

        while let point = frontier.dequeue() {
            guard seen.insert(point).inserted else { continue }

            switch grid[point] {
            case "#":
                return
            case "O":
                pushed.append(point)
                frontier.enqueue(point + step)
            case "[":
                pushed.append(point)
                frontier.enqueue(point + step)
                frontier.enqueue(point + Direction.right.point)
            case "]":
                pushed.append(point)
                frontier.enqueue(point + step)
                frontier.enqueue(point + Direction.left.point)
            default:
                continue
            }
        }

        let contents = pushed.map { grid[$0] }
        for point in pushed { grid[point] = "." }
        for (point, content) in zip(pushed, contents) { grid[point + step] = content }
        robot = robot + step
    }

    /// Reads the warehouse map and the robot's moves, which follow a blank line.
    ///
    /// With `expandWarehouse` each cell is doubled in width: walls and floor are repeated, a box
    /// becomes `[]`, and the robot is followed by a floor cell.
    func parse(_ input: [String], expandWarehouse: Bool) -> (Grid<String>, [Direction]) {
        let blankLine = input.firstIndex(of: "") ?? input.count
        var gridLines = Array(input[..<blankLine])
        let movements = input[blankLine...].joined().compactMap { Direction(arrow: $0) }

        if expandWarehouse {
            gridLines = gridLines.map { line in
                line.map { tile -> String in
                    switch tile {
                    case "#": "##"
                    case "O": "[]"
                    case "@": "@."
                    default: ".."
                    }
                }.joined()
            }
        }

        return (Grid(gridLines), movements)
    }
}
