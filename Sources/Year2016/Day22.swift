import StandardLibraries

/// Day 22: Grid Computing.
///
/// A grid of storage nodes each has a size, an amount used and an amount available. Part 1 counts
/// pairs of nodes where one's data would fit on the other. Part 2 is a sliding-tile puzzle in
/// disguise.
public struct Day22 {
    public init() {}

    /// Part 1: the number of "viable pairs" - node A is not empty, A and B are different nodes
    /// and A's data fits in B's available space.
    public func part1(_ input: [String]) -> Int {
        let nodes = parseNodes(input)
        return nodes.reduce(0) { total, node in
            guard node.used > 0 else { return total }
            return total + nodes.count { $0.point != node.point && $0.available >= node.used }
        }
    }

    /// Part 2: the fewest moves to bring the data from the top-right node to the top-left.
    ///
    /// Since there is exactly one empty node, data only moves by sliding it into the empty node,
    /// like the gap in a sliding-tile puzzle. So the state is just where the empty node and the
    /// wanted data are; every other node's contents are fixed. The empty node can swap with a
    /// neighbour only if that neighbour's data fits in it, which makes oversized nodes act as
    /// walls. Breadth first search then gives the fewest moves.
    public func part2(_ input: [String]) -> Int {
        let nodes = parseNodes(input)
        guard let empty = nodes.first(where: { $0.used == 0 }) else { return 0 }
        let (_, maxPoint) = nodes.map(\.point).extremes()
        let nodesByPoint = Dictionary(uniqueKeysWithValues: nodes.map { ($0.point, $0) })

        let start = State(empty: empty.point, data: Point(maxPoint.x, 0))

        return BreadthFirstSearch.shortestDistance(
            from: start,
            isGoal: { $0.data == .zero },
            neighbours: { state -> [State] in
                guard let emptyNode = nodesByPoint[state.empty] else { return [] }
                return state.empty.cardinalNeighbors().compactMap { neighbour in
                    guard let node = nodesByPoint[neighbour], node.used <= emptyNode.size else { return nil }
                    // Sliding the neighbour's data into the gap drags the wanted data along if it was there.
                    return State(empty: neighbour, data: neighbour == state.data ? state.empty : state.data)
                }
            }
        ) ?? -1
    }

    /// Where the empty node and the data we want to move currently are.
    private struct State: Hashable {
        let empty: Point
        let data: Point
    }

    private func parseNodes(_ input: [String]) -> [Node] {
        input.compactMap { try? Node($0) }
    }

    struct Node: Hashable {
        let point: Point
        let size: Int
        let used: Int
        let available: Int

        private static let regex = try! RegularExpression(
            pattern: #"^/dev/grid/node-x(\d+)-y(\d+)\s+(\d+)T\s+(\d+)T\s+(\d+)T\s+\d+%$"#
        )

        /// Reads `/dev/grid/node-x0-y0     89T   65T    24T   73%`. The header lines of the
        /// `df` output do not match and so are rejected.
        init(_ value: String) throws {
            let match = try Self.regex.match(value)
            point = Point(try match.integer(at: 0), try match.integer(at: 1))
            size = try match.integer(at: 2)
            used = try match.integer(at: 3)
            available = try match.integer(at: 4)
        }
    }
}
