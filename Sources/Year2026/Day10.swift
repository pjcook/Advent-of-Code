import StandardLibraries

/// Day 10 of Advent of Code 2026: Icy Expanse.
///
/// The input is a series of regions separated by blank lines. Each region is a fenced-off maze of
/// paths (`.`), crystals (`#`), robots (`@`) and shelters (`S`), with one shelter per robot.
/// The answer for each part is the product of the fewest instructions needed for every region.
public struct Day10 {
    public init() {}

    private let robot = "@"
    private let shelter = "S"
    private let crystal = "#"

    /// Part 1: robots are instructed individually, so each region costs the sum of every robot's
    /// shortest walk to a shelter.
    public func part1(_ input: [String]) -> Int {
        parse(input).map { individualMoves(in: $0) }.reduce(1, *)
    }

    /// Part 2: robots are instructed in broadcast mode, so every instruction moves all of the robots
    /// that can follow it. Each region costs the length of the shortest shared instruction sequence
    /// that leaves every robot on a shelter.
    public func part2(_ input: [String]) -> Int {
        parse(input).map { broadcastMoves(in: $0) }.reduce(1, *)
    }
}

// MARK: - Part 1
extension Day10 {
    /// The total number of instructions needed to walk each robot to a shelter on its own.
    ///
    /// Regions are fenced off from each other, so the first shelter a robot can reach is its shelter.
    func individualMoves(in grid: Grid<String>) -> Int {
        let robots = grid.points(for: robot)
        let shelters = grid.points(for: shelter)
        var total = 0

        robotLoop: for robot in robots {
            for shelter in shelters {
                let cost = grid.dijkstra(start: robot, end: shelter) { _ in
                    1
                } canEnter: { point in
                    grid[point] != crystal
                }
                if cost != -1 {
                    total += cost
                    continue robotLoop
                }
            }
        }

        return total
    }
}

// MARK: - Part 2
extension Day10 {
    /// The positions of every robot in a region, one robot per lane, each stored as the cell index
    /// `y * width + x`.
    ///
    /// A `SIMD16` is a fixed-size value type, so unlike an array it needs no heap allocation and is
    /// cheap to hash. That matters because the search below stores millions of these. Unused lanes
    /// are left as zero, so they never affect equality. This limits a region to 16 robots.
    typealias State = SIMD16<UInt16>

    /// The fewest broadcast instructions that leave every robot in `grid` on its own shelter.
    ///
    /// Each robot is paired with the shelter in its fenced-off area. The search is A* over the
    /// combined positions of all robots, where one instruction moves every robot that isn't blocked.
    ///
    /// - Returns: The number of instructions, or `-1` if there is no solution.
    func broadcastMoves(in grid: Grid<String>) -> Int {
        let robots = grid.points(for: robot)
        let shelters = grid.points(for: shelter)
        let width = grid.bottomRight.x
        let height = grid.bottomRight.y
        let count = robots.count
        precondition(count <= State.scalarCount, "More robots than SIMD lanes")

        // Look up walkable cells in an array rather than comparing strings in the inner loop.
        // Every region has a crystal border, so stepping from a walkable cell never leaves the grid.
        var walkable = [Bool](repeating: false, count: width * height)
        for y in 0..<height {
            for x in 0..<width {
                walkable[y * width + x] = grid[Point(x, y)] != crystal
            }
        }
        let offsets = [-1, 1, -width, width]   // left, right, up, down

        // Pair each robot with the shelter it can reach, using the distance map from every shelter.
        // The map for a robot's own shelter is kept for the heuristic below.
        let shelterCells = shelters.map { $0.y * width + $0.x }
        let shelterMaps = shelterCells.map { distances(to: $0, walkable: walkable, offsets: offsets) }
        var startCells = [Int]()
        var goalCells = [Int]()
        var maps = [[Int]]()
        for robot in robots {
            let cell = robot.y * width + robot.x
            guard let index = shelterMaps.firstIndex(where: { $0[cell] != .max }) else { return -1 }
            startCells.append(cell)
            goalCells.append(shelterCells[index])
            maps.append(shelterMaps[index])
        }

        func pack(_ cells: [Int]) -> State {
            var state = State()
            for (lane, cell) in cells.enumerated() {
                state[lane] = UInt16(cell)
            }
            return state
        }
        let start = pack(startCells)
        let goal = pack(goalCells)

        // A lower bound on the instructions left: the robot furthest from its shelter must still
        // get there. It never overestimates, and one instruction changes any robot's distance by at
        // most 1, so the first time A* reaches the goal the cost is the minimum.
        func heuristic(_ state: State) -> Int {
            var furthest = 0
            for lane in 0..<count {
                furthest = max(furthest, maps[lane][Int(state[lane])])
            }
            return furthest
        }

        let queue = PriorityQueue<State>()
        var bestCost = [start: 0]
        queue.enqueue(start, priority: heuristic(start))

        while let current = queue.dequeue() {
            let cost = bestCost[current] ?? 0
            if current == goal { return cost }

            for offset in offsets {
                // Every robot moves if the target is walkable, otherwise it stays put.
                var moved = current
                for lane in 0..<count {
                    let target = Int(current[lane]) + offset
                    if walkable[target] { moved[lane] = UInt16(target) }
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

    /// The walking distance from every cell to `goal`, found with a breadth-first search outwards.
    ///
    /// - Parameters:
    ///   - goal: The cell index to measure to.
    ///   - walkable: Whether each cell index can be entered.
    ///   - offsets: The index change for each of the four moves.
    /// - Returns: A distance for every cell index. Cells that can't reach `goal` hold `Int.max`.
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

// MARK: - Parsing
extension Day10 {
    /// Splits the input into one grid per blank-line-separated region.
    func parse(_ input: [String]) -> [Grid<String>] {
        input.split(separator: "").map { Grid<String>(Array($0)) }
    }
}
