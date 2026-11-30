import StandardLibraries

/// Day 13: A Maze of Twisty Little Cubicles.
///
/// The maze is never given explicitly: each coordinate is a wall or open space according to a
/// formula that counts bits. Because every step costs the same, breadth first search finds both
/// the shortest route to a target (part 1) and every location reachable within a step limit
/// (part 2). Both searches are confined to the `size` area given.
public struct Day13 {
    public init() {}

    private static let start = Point(1, 1)

    /// Part 1: the fewest steps from (1,1) to `destination`.
    public func part1(_ input: Int, size: Point, destination: Point) -> Int {
        BreadthFirstSearch.shortestDistance(
            from: Day13.start,
            isGoal: { $0 == destination },
            neighbours: { openNeighbours(of: $0, input: input, size: size) }
        ) ?? -1
    }

    /// Part 2: how many locations can be reached in at most 50 steps.
    public func part2(_ input: Int, size: Point) -> Int {
        BreadthFirstSearch.distances(
            from: Day13.start,
            maxDistance: 50,
            neighbours: { openNeighbours(of: $0, input: input, size: size) }
        ).count
    }
}

extension Day13 {
    /// The open squares above, below, left and right of `point` that lie inside the area.
    private func openNeighbours(of point: Point, input: Int, size: Point) -> [Point] {
        [point.up(), point.down(), point.left(), point.right()].filter { neighbour in
            neighbour.isValid(max: size) && isOpen(neighbour, input: input)
        }
    }

    /// A square is open when `x*x + 3*x + 2*x*y + y + y*y + input` has an even number of 1 bits
    /// in binary.
    func isOpen(_ point: Point, input: Int) -> Bool {
        let (x, y) = (point.x, point.y)
        let value = x * x + 3 * x + 2 * x * y + y + y * y + input
        return value.nonzeroBitCount.isMultiple(of: 2)
    }
}
