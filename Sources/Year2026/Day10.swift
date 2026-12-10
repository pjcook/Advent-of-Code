import StandardLibraries

/// Day 10 of Advent of Code 2026.
///
/// Awaiting a solution: this is a placeholder template and both parts currently return `0`.
public struct Day10 {
    public init() {}

    let robot = "@"
    let shelter = "S"
    let crystal = "#"
    let path = "."
    let movement: [Direction] = [.up, .down, .left, .right]

    /// Part 1: not yet solved.
    public func part1(_ input: [String]) -> Int {
        parse(input).map { solve($0) }.reduce(1) { $0 * $1 }
    }

    /// Part 2: not yet solved.
    public func part2(_ input: [String]) -> Int {
        parse(input).map { solve2($0) }.reduce(1) { $0 * $1 }
    }
}

extension Day10 {
    func solve(_ grid: Grid<String>) -> Int {
        let robots = grid.points(for: robot)
        let shelters = grid.points(for: shelter)
        var total = 0

        mainLoop: for robot in robots {
            for shelter in shelters {
                let cost = grid.dijkstra(start: robot, end: shelter) { point in
                    1
                } canEnter: { point in
                    grid[point] != crystal
                }
                if cost != -1 {
                    total += cost
                    continue mainLoop
                }
            }
        }

        return total
    }

    func solve2(_ grid: Grid<String>) -> Int {
        let robots = grid.points(for: robot)
        let shelters = grid.points(for: shelter)

        return broadcastSteps(starts: robots, ends: shelters, grid: grid)
    }
    typealias State = SIMD16<UInt16>
    func broadcastSteps(starts: [Point], ends: [Point], grid: Grid<String>) -> Int {
        let width = grid.bottomRight.x
        let height = grid.bottomRight.y
        let count = starts.count
        precondition(count <= State.scalarCount, "More robots than SIMD lanes")

        // Walkable table, built once (step 2)
        var walkable = [Bool](repeating: false, count: width * height)
        for y in 0..<height {
            for x in 0..<width {
                walkable[y * width + x] = grid[Point(x, y)] != crystal
            }
        }
        let offsets = [-1, 1, -width, width]   // left, right, up, down

        // Pack each robot's cell index into one lane (step 3)
        func pack(_ points: [Point]) -> State {
            var state = State()
            for (i, point) in points.enumerated() {
                state[i] = UInt16(point.y * width + point.x)
            }
            return state
        }
        let start = pack(starts)
        let goal = pack(ends)

        // One distance map per robot, measured to that robot's own shelter
        let maps = ends.map {
            distances(to: $0.y * width + $0.x, walkable: walkable, offsets: offsets)
        }

        // Lower bound on the moves left: the furthest-away robot must still get home.
        // Consistent because one move changes any robot's distance by at most 1.
        func heuristic(_ state: State) -> Int {
            var worst = 0
            for i in 0..<count {
                worst = max(worst, maps[i][Int(state[i])])
            }
            return worst
        }

        let queue = PriorityQueue<State>()
        var bestCost = [start: 0]
        queue.enqueue(start, priority: heuristic(start))

        while let current = queue.dequeue() {
            let cost = bestCost[current] ?? 0
            if current == goal { return cost }

            for offset in offsets {
                var moved = current
                for i in 0..<count {
                    let target = Int(current[i]) + offset
                    if walkable[target] { moved[i] = UInt16(target) }
                }

                let newCost = cost + 1
                if newCost < bestCost[moved, default: .max] {
                    bestCost[moved] = newCost
                    queue.enqueue(moved, priority: newCost + heuristic(moved))
                }
            }
        }
        return -1
    }

    /// BFS outwards from `goal`, giving every reachable cell's walking distance to it.
    /// Unreachable cells stay `Int.max`.
    func distances(to goal: Int, walkable: [Bool], offsets: [Int]) -> [Int] {
        var distance = [Int](repeating: .max, count: walkable.count)
        distance[goal] = 0
        var queue = [goal]
        var head = 0
        while head < queue.count {
            let cell = queue[head]
            head += 1
            for offset in offsets {
                let neighbour = cell + offset
                if walkable[neighbour], distance[neighbour] == .max {
                    distance[neighbour] = distance[cell] + 1
                    queue.append(neighbour)
                }
            }
        }
        return distance
    }
}

extension Day10 {
    func parse(_ input: [String]) -> [Grid<String>] {
        var grids = [Grid<String>]()
        var lines = [String]()

        for i in 0..<input.count {
            let line = input[i]
            if line.isEmpty {
                let grid = Grid<String>(lines)
                grids.append(grid)
                lines = []
            } else {
                lines.append(line)
            }
        }

        if !lines.isEmpty {
            let grid = Grid<String>(lines)
            grids.append(grid)
            lines = []
        }

        return grids
    }
}
