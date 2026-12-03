import StandardLibraries

/// Day 3 of Advent of Code 2026.
///
/// Awaiting a solution: this is a placeholder template and both parts currently return `0`.
public struct Day3 {
    public init() {}

    /// Part 1: not yet solved.
    public func part1(_ input: [String]) -> Int {
        let grid = Grid<String>(input)
        var count = 0

        // Traverse the grid from top left to bottom right
        for y in (0..<grid.rows) {
            for x in (0..<grid.columns) {
                let point = Point(x,y)

                // Only check if the current point contains a tree "#"
                guard grid[point] == "#" else { continue }
                count += checkForSquares(for: point, grid: grid)
            }
        }

        return count
    }

    /// Part 2: not yet solved.
    public func part2(_ input: [String]) -> Int {
        let grid = Grid<String>(input)
        var count = 0

        // Traverse the grid from top left to bottom right
        for y in (0..<grid.rows) {
            for x in (0..<grid.columns) {
                let point = Point(x,y)

                // Only check if the current point contains a tree "#"
                guard grid[point] == "#" else { continue }
                count += checkForSquares(for: point, grid: grid)
                count += checkForDiamonds(for: point, grid: grid)
            }
        }

        return count
    }

    private func checkForSquares(for point: Point, grid: Grid<String>) -> Int {
        var count = 0
        // Traverse horizontally right from the current tree finding any subsequent trees on the same row
        var nextX = findNextTree(direction: .right, from: point, grid: grid)
        while true {
            guard let xPoint = nextX else { break }
            // form a square using DX as the length of a side
            let dx = xPoint.x - point.x
            let y = point.y + dx
            let yPoint = Point(point.x, y)
            if yPoint.isValid(max: grid.bottomRight), grid[yPoint] == "#" {
                let finalCorner = Point(xPoint.x, y)
                if grid[finalCorner] == "#" {
                    count += 1
                }
            }
            nextX = findNextTree(direction: .right, from: xPoint, grid: grid)
        }
        return count
    }

    private func checkForDiamonds(for point: Point, grid: Grid<String>) -> Int {
        var count = 0
        guard Point(point.x+1, point.y+1).isValid(max: grid.bottomRight) else { return 0 }
        for y in (point.y+1..<grid.rows) {
            for x in (point.x+1..<grid.columns) {
                let p2 = Point(x,y)
                // Process only trees
                guard grid[p2] == "#" else { continue }
                let dx = p2.x - point.x
                let dy = p2.y - point.y

                let p3 = Point(p2.x - dy, p2.y + dx)
                guard p3.isValid(max: grid.bottomRight), grid[p3] == "#" else { continue }

                let p4 = Point(p3.x - dx, p3.y - dy)
                guard p4.isValid(max: grid.bottomRight), grid[p4] == "#" else { continue }
                count += 1
            }
        }

        return count
    }

    private func findNextTree(direction: Direction, from: Point, grid: Grid<String>) -> Point? {
        var point = from

        while point.isValid(max: grid.bottomRight) {
            switch direction {
                case .right: point = point.right()
                case .left: point = point.left()
                case .up: point = point.up()
                case .down: point = point.down()
            }
            if point.isValid(max: grid.bottomRight), grid[point] == "#" {
                return point
            }
        }

        return nil
    }
}
