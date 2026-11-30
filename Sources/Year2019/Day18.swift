import StandardLibraries

/// Day 18: Many-Worlds Interpretation.
///
/// A maze contains keys (lowercase letters), doors (the matching uppercase letters, impassable
/// until their key has been collected) and walls. Starting from `@`, collect every key in the
/// fewest steps. In part 2 the start is walled off into four separate vaults, each with its own
/// robot; all four can be moved, one step at a time, and they share the keys they collect.
///
/// A direct search over every step of the maze would be hopelessly large, so the maze is boiled
/// down first:
/// 1. The only places that matter are the start positions and the keys. A breadth-first search
///    from each one finds every key reachable from it, the distance, and which doors lie on the
///    route (as a bitmask). Corridors are never searched again.
/// 2. A Dijkstra-style search then runs over (where each robot is, which keys are held). A move
///    to a key is allowed if its doors are all among the keys held, and results in that key
///    being held. Several different orders of collecting keys reach the same state, so only the
///    cheapest route to each state is kept.
///
/// Move costs are small integers, so the priority queue is a "bucket queue": an array indexed by
/// total distance. All states at distance `d` are handled before any at `d + 1`, so the first
/// time a state with every key is taken from the queue its distance is the answer.
public struct Day18 {
    public init() {}

    /// An edge between two points of interest (a start or a key) in the reduced graph.
    private struct KeyRoute {
        /// The index of the key at the far end.
        let target: Int
        let distance: Int
        /// Bitmask of the doors that must be open to take this route.
        let doors: Int
    }

    /// Part 1: the fewest steps to collect every key from the single start in the map.
    public func part1(_ input: [String]) -> Int {
        shortestPath(grid: input.filter { !$0.isEmpty }.map { Array($0.utf8) })
    }

    /// Part 2: the fewest total steps to collect every key once the centre of the map is split
    /// into four vaults, each with its own robot.
    ///
    /// The three-by-three area around `@` is replaced by walls with a robot in each corner, and
    /// the same search is used with four robots.
    public func part2(_ input: [String]) -> Int {
        var grid = input.filter { !$0.isEmpty }.map { Array($0.utf8) }
        for (row, line) in grid.enumerated() {
            guard let col = line.firstIndex(of: UInt8(ascii: "@")) else { continue }
            let patch = ["@#@", "###", "@#@"]
            for (dr, replacement) in zip(-1...1, patch) {
                for (dc, cell) in zip(-1...1, replacement.utf8) {
                    grid[row + dr][col + dc] = cell
                }
            }
            break
        }
        return shortestPath(grid: grid)
    }

    /// Breadth-first search from `origin`, recording every key reachable from it with the
    /// distance and the doors passed on the way.
    ///
    /// The search does not stop at keys or doors: it simply notes the doors seen so far on each
    /// path, since the doors only matter later, when the state's held keys are known. Because the
    /// maze's corridors form a tree-like structure, the first path found to a square is the
    /// shortest one, and the doors on it are the ones that must be opened.
    ///
    /// - Parameters:
    ///   - nodeIndex: Maps a grid position (`row * width + col`) to its graph node.
    ///   - firstKey: Nodes below this index are starts; only keys (index `firstKey` or above) are reported.
    private func routes(from origin: (row: Int, col: Int), grid: [[UInt8]], nodeIndex: [Int: Int], width: Int, firstKey: Int) -> [KeyRoute] {
        var routes: [KeyRoute] = []
        var seen: Set<Int> = [origin.row * width + origin.col]
        var queue: Queue<(row: Int, col: Int, distance: Int, doors: Int)> = [(origin.row, origin.col, 0, 0)]

        while let current = queue.dequeue() {
            for (dr, dc) in [(-1, 0), (1, 0), (0, -1), (0, 1)] {
                let row = current.row + dr
                let col = current.col + dc
                guard grid.indices.contains(row), grid[row].indices.contains(col) else { continue }
                let cell = grid[row][col]
                let id = row * width + col
                guard cell != UInt8(ascii: "#"), seen.insert(id).inserted else { continue }

                var doors = current.doors
                if (UInt8(ascii: "A")...UInt8(ascii: "Z")).contains(cell) {
                    doors |= 1 << Int(cell - UInt8(ascii: "A"))
                }
                if let target = nodeIndex[id], target >= firstKey {
                    routes.append(KeyRoute(target: target, distance: current.distance + 1, doors: doors))
                }
                queue.enqueue((row, col, current.distance + 1, doors))
            }
        }

        return routes
    }

    /// The fewest steps for the robots (one per `@` in `grid`) to collect every key.
    ///
    /// A search state is packed into one integer: the 26 low bits say which keys are held, and
    /// each robot's current node is stored in a 5-bit field above them. The nodes number
    /// at most 4 starts plus 26 keys, which fits in 5 bits.
    private func shortestPath(grid: [[UInt8]]) -> Int {
        let width = grid.map(\.count).max() ?? 0

        // The first nodes are the starts, the remaining nodes are keys.
        var points: [(row: Int, col: Int)] = []
        var nodeIndex: [Int: Int] = [:]
        for (row, line) in grid.enumerated() {
            for (col, cell) in line.enumerated() where cell == UInt8(ascii: "@") {
                nodeIndex[row * width + col] = points.count
                points.append((row, col))
            }
        }
        let startCount = points.count

        // The key bit for each node (zero for starts).
        var keyBits = Array(repeating: 0, count: startCount)
        for (row, line) in grid.enumerated() {
            for (col, cell) in line.enumerated() where (UInt8(ascii: "a")...UInt8(ascii: "z")).contains(cell) {
                nodeIndex[row * width + col] = points.count
                points.append((row, col))
                keyBits.append(1 << Int(cell - UInt8(ascii: "a")))
            }
        }
        let allKeys = keyBits.reduce(0, |)
        let graph = points.map { routes(from: $0, grid: grid, nodeIndex: nodeIndex, width: width, firstKey: startCount) }

        let keyBitCount = 26
        let nodeBitCount = 5
        let keyMask = (1 << keyBitCount) - 1
        let nodeMask = (1 << nodeBitCount) - 1

        var initial = 0
        for robot in 0..<startCount {
            initial |= robot << (keyBitCount + robot * nodeBitCount)
        }

        // The cheapest known distance to each state, and the states waiting at each distance.
        var best: [Int: Int] = [initial: 0]
        var buckets: [[Int]] = [[initial]]
        var distance = 0

        while distance < buckets.count {
            for state in buckets[distance] {
                // Skip entries superseded by a cheaper route found after they were queued.
                guard best[state] == distance else { continue }
                let keys = state & keyMask
                if keys == allKeys { return distance }

                for robot in 0..<startCount {
                    let shift = keyBitCount + robot * nodeBitCount
                    let node = (state >> shift) & nodeMask
                    for route in graph[node] {
                        let bit = keyBits[route.target]
                        guard keys & bit == 0, route.doors & ~keys == 0 else { continue }

                        // Move this robot to the key and add the key to those held.
                        let next = (state & ~(nodeMask << shift) & ~keyMask) | route.target << shift | (keys | bit)
                        let cost = distance + route.distance
                        guard cost < best[next, default: Int.max] else { continue }
                        best[next] = cost
                        if cost >= buckets.count {
                            buckets.append(contentsOf: Array(repeating: [], count: cost - buckets.count + 1))
                        }
                        buckets[cost].append(next)
                    }
                }
            }
            buckets[distance] = []
            distance += 1
        }

        return 0
    }
}
