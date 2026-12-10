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
        let paths = findPaths(from: robots, to: shelters, in: grid)
        let starts = paths.map { $0.first! }
        let ends = paths.map { $0.last! }

        print("Starting grid")
        let results = dijkstraPath(starts: starts, ends: ends, bottomRight: grid.bottomRight) { _ in
            1
        } canEnter: { point in
            grid[point] != crystal
        }

        print("Finished grid", results.count - 1)

//        instructions(for: paths)

        return results.count - 1
    }

    func instructions(for paths: [[Point]]) {
        for path in paths {
            var instructions = ""
            for i in 1..<path.count {
                let direction = path[i].direction(from: path[i-1])
                instructions += direction.description
            }
            print(instructions)
        }
        print("Total", paths.reduce(0, { $0 + $1.count }))
    }

    func findPaths(from robots: [Point], to shelters: [Point], in grid: Grid<String>) -> [[Point]] {
        var paths = [[Point]]()

        mainLoop: for robot in robots {
            for shelter in shelters {
                let path = grid.dijkstraPath(start: robot, end: shelter) { point in
                    1
                } canEnter: { point in
                    grid[point] != crystal
                }

                if path.0 != [shelter] {
                    paths.append(path.0)
                    continue mainLoop
                }
            }
        }

        return paths
    }

    func dijkstraPath(starts: [Point], ends: [Point], bottomRight: Point, calculateScore: (Point) -> Int, canEnter: (Point) -> Bool) -> [[Point]] {
        let queue = PriorityQueue<[Point]>()
        queue.enqueue(starts, priority: 0)
        var cameFrom = [[Point]:[Point]]()
        var costSoFar = [[Point]: Int]()
        costSoFar[starts] = 0

        // calculate shortest path
        while !queue.isEmpty {
            // Using a priority queue means we always pick the next cheapest value
            let current = queue.dequeue()!
            if current == ends {
                break   // exit early
            }

            for direction in Direction.allCases {
                var newPositions = [Point]()
                for point in current {
                    let next = point.moved(direction)
                    if canEnter(next) {
                        newPositions.append(next)
                    } else {
                        newPositions.append(point)
                    }
                }
                guard newPositions != current else { continue }
                let newCost = costSoFar[current, default: 0] + 1
                if newCost < costSoFar[newPositions, default: Int.max] {
                    costSoFar[newPositions] = newCost
                    queue.enqueue(newPositions, priority: newCost)
                    cameFrom[newPositions] = current
                }
            }
        }

        var path = [[Point]]()
        var current: [Point]? = ends
        while current != nil {
            path.append(current!)
            current = cameFrom[current!]
        }

        return path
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
