/// Cheapest-route search over any state type, for moves that cost different amounts.
///
/// This is the weighted partner of ``BreadthFirstSearch``. A *state* might be a point on a map, the
/// positions of several robots at once, or a position plus the keys collected so far. Provide the
/// states reachable in one move, with the cost of each, and the search finds the cheapest way to a goal.
///
/// With no heuristic this is Dijkstra's algorithm. Supplying a heuristic turns it into A*, which
/// explores far fewer states when you can estimate how far a state is from the goal.
///
/// - Tip: A search over many things moving together, such as several robots, can have millions of
///   states, so the memory used per state matters. A fixed-size value type such as
///   `SIMD16<UInt16>` (one lane per robot, holding a cell index) is `Hashable`, needs no heap
///   allocation, and is much lighter than an array of ``Point``.
public enum AStarSearch {

    /// The lowest total cost of reaching a state that satisfies `isGoal`.
    ///
    /// ```swift
    /// // Cheapest way from 1 to 10 when adding one costs 1 and doubling costs 3.
    /// AStarSearch.shortestDistance(from: 1, isGoal: { $0 == 10 }) {
    ///     [(state: $0 + 1, cost: 1), (state: $0 * 2, cost: 3)]
    /// }   // 6
    /// ```
    ///
    /// The heuristic must never overestimate the cost still to go, otherwise the result may not be the
    /// cheapest. For the first goal reached to be exact it should also be consistent: moving to a
    /// neighbour must never reduce the estimate by more than the cost of that move.
    ///
    /// - Parameters:
    ///   - start: The state to begin from.
    ///   - isGoal: Returns `true` for a state that counts as the destination.
    ///   - heuristic: An estimate of the cost from a state to the nearest goal. Defaults to zero,
    ///     which makes this Dijkstra's algorithm.
    ///   - neighbours: The states reachable from a state in one move, each with the cost of that move.
    ///     Costs must not be negative.
    /// - Returns: The total cost, or `nil` if no goal state can be reached.
    public static func shortestDistance<State: Hashable>(
        from start: State,
        isGoal: (State) -> Bool,
        heuristic: (State) -> Int = { _ in 0 },
        neighbours: (State) -> some Sequence<(state: State, cost: Int)>
    ) -> Int? {
        var bestCost: [State: Int] = [start: 0]
        let queue = PriorityQueue<State>()
        queue.enqueue(start, priority: heuristic(start))

        while let state = queue.dequeue() {
            // A state may be queued more than once as cheaper routes to it are found; the table
            // always holds the cheapest cost so far.
            let cost = bestCost[state, default: 0]
            if isGoal(state) { return cost }

            for (next, moveCost) in neighbours(state) {
                let newCost = cost + moveCost
                if newCost < bestCost[next, default: .max] {
                    bestCost[next] = newCost
                    queue.enqueue(next, priority: newCost + heuristic(next))
                }
            }
        }
        return nil
    }
}
