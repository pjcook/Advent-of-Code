extension Grid {

    /// The walking distance from every cell to `goal`, as a flat array parallel to ``items``.
    ///
    /// This runs one breadth-first search outwards from `goal`, so it costs the same as a single
    /// shortest-path search but answers it for every cell at once. Because it is an array rather than a
    /// dictionary, looking up a cell is very cheap. That makes it a good heuristic for A*: the true
    /// distance ignoring other obstacles is a much tighter estimate than Manhattan distance in a maze.
    ///
    /// ```swift
    /// let grid = Grid(["S.#",
    ///                  "..#",
    ///                  "#.E"])
    /// let distances = grid.distanceMap(to: Point(2, 2)) { grid[$0] != "#" }
    /// distances[grid.index(for: Point(0, 0))]   // 4
    /// distances[grid.index(for: Point(0, 2))]   // Int.max, a wall that can't be entered
    /// ```
    ///
    /// - Parameters:
    ///   - goal: The cell to measure distances to. It has distance `0`, whether or not `canEnter` allows it.
    ///   - canEnter: Whether a cell can be walked through.
    /// - Returns: A distance for every cell. Cells that can't reach `goal` hold `Int.max`.
    public func distanceMap(to goal: Point, canEnter: (Point) -> Bool) -> [Int] {
        var distance = [Int](repeating: .max, count: items.count)
        guard goal.isValid(max: bottomRight) else { return distance }

        let walkable = (0..<items.count).map { canEnter(point(for: $0)) }
        let goalIndex = index(for: goal)
        distance[goalIndex] = 0
        var queue = [goalIndex]
        var head = 0

        func visit(_ neighbour: Int, from cell: Int) {
            if walkable[neighbour], distance[neighbour] == .max {
                distance[neighbour] = distance[cell] + 1
                queue.append(neighbour)
            }
        }

        while head < queue.count {
            let cell = queue[head]
            head += 1
            if cell % columns > 0 { visit(cell - 1, from: cell) }
            if cell % columns < columns - 1 { visit(cell + 1, from: cell) }
            if cell >= columns { visit(cell - columns, from: cell) }
            if cell < items.count - columns { visit(cell + columns, from: cell) }
        }

        return distance
    }
}
