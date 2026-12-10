/// Breadth-first search over any state type.
///
/// Many puzzles ask "what is the fewest steps from here to there?" where a *state* might be a point
/// on a map, a lift-and-floor arrangement, or a position plus the keys collected so far. Provide a
/// way to list the states reachable in one step and these functions do the rest. Because every move
/// costs the same, the first time a state is seen is guaranteed to be by the shortest route.
///
/// For moves with different costs use ``AStarSearch`` (Dijkstra, or A* with a heuristic) instead.
public enum BreadthFirstSearch {

    /// The fewest steps needed to reach a state that satisfies `isGoal`.
    ///
    /// ```swift
    /// // Fewest steps from 1 to 10 when you can add one or double.
    /// BreadthFirstSearch.shortestDistance(from: 1, isGoal: { $0 == 10 }) { [$0 + 1, $0 * 2] }   // 4
    /// ```
    ///
    /// - Parameters:
    ///   - start: The state to begin from.
    ///   - isGoal: Returns `true` for a state that counts as the destination.
    ///   - neighbours: The states reachable from a state in a single step.
    /// - Returns: The number of steps, or `nil` if no goal state can be reached.
    public static func shortestDistance<State: Hashable>(
        from start: State,
        isGoal: (State) -> Bool,
        neighbours: (State) -> some Sequence<State>
    ) -> Int? {
        var seen: Set<State> = [start]
        var queue: Queue<(state: State, distance: Int)> = [(start, 0)]

        while let (state, distance) = queue.dequeue() {
            if isGoal(state) { return distance }

            for next in neighbours(state) where seen.insert(next).inserted {
                queue.enqueue((next, distance + 1))
            }
        }
        return nil
    }

    /// The fewest steps from `start` to every state that can be reached from it.
    ///
    /// Use this when you need distances to many destinations, or the number of states reachable
    /// within a step budget:
    ///
    /// ```swift
    /// let distances = BreadthFirstSearch.distances(from: start, neighbours: openNeighbours)
    /// let within64 = distances.values.filter { $0 <= 64 }.count
    /// ```
    ///
    /// - Parameters:
    ///   - start: The state to begin from. It has distance `0`.
    ///   - maxDistance: When set, states further than this many steps away are not explored.
    ///   - neighbours: The states reachable from a state in a single step.
    public static func distances<State: Hashable>(
        from start: State,
        maxDistance: Int? = nil,
        neighbours: (State) -> some Sequence<State>
    ) -> [State: Int] {
        var distances: [State: Int] = [start: 0]
        var queue: Queue<State> = [start]

        while let state = queue.dequeue() {
            let distance = distances[state, default: 0]
            if let maxDistance, distance >= maxDistance { continue }

            for next in neighbours(state) where distances[next] == nil {
                distances[next] = distance + 1
                queue.enqueue(next)
            }
        }
        return distances
    }

    /// Every state reachable from `start`, including `start` itself.
    ///
    /// Handy for flood-filling a region or counting the members of a connected group.
    public static func reachable<State: Hashable>(
        from start: State,
        neighbours: (State) -> some Sequence<State>
    ) -> Set<State> {
        Set(distances(from: start, neighbours: neighbours).keys)
    }
}
