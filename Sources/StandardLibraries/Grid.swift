import Foundation

/// A position plus the direction faced, for walking a grid or maze.
///
/// Because it is `Hashable`, a runner can be stored in a set to detect when a walk has revisited the
/// same position facing the same way.
public struct MazeRunner: Hashable {
    public var point: Point
    public var direction: Direction
    public init(point: Point, direction: Direction) {
        self.point = point
        self.direction = direction
    }
}

/// A rectangular grid of values stored row by row, addressed by `x` (column) and `y` (row).
///
/// `(0, 0)` is the top-left cell and `y` increases downwards, matching ``Point``. The grid can be built
/// from lines of text, indexed with `grid[x, y]` or `grid[point]`, searched, rotated, drawn and used for
/// shortest-path searches.
///
/// ```swift
/// var grid: Grid<String> = Grid(["#.#",
///                                "..."])
/// grid.columns            // 3
/// grid.rows               // 2
/// grid[1, 0]              // "."
/// grid[Point(0, 0)] = "@"
/// grid.points(for: ".")   // [(1,0), (0,1), (1,1), (2,1)]
/// ```
///
/// - Important: Subscripts don't check that `x` is within `0..<columns`; an `x` that is too large
///   reads from the following row. Use ``Point/isValid(max:)`` with ``bottomRight`` to check first.
public struct Grid<T: Hashable>: Hashable {
    /// The number of rows: `items.count / columns`.
    public var rows: Int {
        items.count / columns
    }
    /// The number of cells in each row.
    public let columns: Int
    /// The cells in row-major order: the whole first row, then the second, and so on.
    public var items: [T]
    /// The size of the grid as a point, `(columns, rows)`.
    ///
    /// This is one past the last valid cell, so it works as the exclusive `max` for
    /// ``Point/cardinalNeighbors(_:min:max:)`` and ``Point/isValid(max:)``.
    public var bottomRight: Point {
        Point(columns, rows)
    }

    /// Creates a grid from a flat list of cells.
    ///
    /// - Parameters:
    ///   - columns: How many cells make up each row.
    ///   - items: The cells in row-major order. Its count should be a multiple of `columns`.
    public init(columns: Int, items: [T]) {
        self.columns = columns
        self.items = items
    }
    
    /// The cell at column `x` and row `y`.
    public subscript(x: Int, y: Int) -> T {
        get {
            let index = x + y * columns
            return items[index]
        }
        set {
            let index = x + y * columns
            items[index] = newValue
        }
    }
    
    /// The cell at `point`.
    public subscript(point: Point) -> T {
        get {
            self[point.x, point.y]
        }
        set {
            self[point.x, point.y] = newValue
        }
    }

    /// Return the item for the given point after checking that the given point is valid for the current grid
    public func item(for point: Point) -> T? {
        guard point.isValid(max: bottomRight) else { return nil }
        return items[index(for: point)]
    }

    /// The position of the cell at `index` in ``items``.
    ///
    /// ```swift
    /// // In a grid with 3 columns, index 4 is the middle of the second row.
    /// grid.point(for: 4)   // (1,1)
    /// ```
    public func point(for index: Int) -> Point {
        Point(index % columns, index / columns)
    }
    
    /// The index in ``items`` of the cell at `point`. The opposite of `point(for: Int)`.
    public func index(for point: Point) -> Int {
        point.x + point.y * columns
    }

    /// First position holding `value`, in reading order (left to right, top to bottom).
    public func firstPoint(for value: T) -> Point? {
        guard let index = items.firstIndex(of: value) else { return nil }
        return point(for: index)
    }

    /// Every position holding `value`, in reading order (left to right, top to bottom).
    public func points(for value: T) -> [Point] {
        var points = [Point]()
        
        for i in (0..<items.count) {
            if items[i] == value {
                points.append(point(for: i))
            }
        }
        
        return points
    }
    
    /// Every position holding any of `values`, in reading order.
    public func points(for values: [T]) -> [Point] {
        var points = [Point]()
        
        for i in (0..<items.count) {
            if values.contains(items[i]) {
                points.append(point(for: i))
            }
        }
        
        return points
    }
    
    /// A dictionary of every position to the value stored there.
    ///
    /// Handy for sparse lookups, but it builds a new dictionary on every access, so keep a copy
    /// if you need it more than once.
    public var points: [Point: T] {
        var points = [Point: T]()
        
        for x in 0..<columns {
            for y in 0..<rows {
                points[Point(x, y)] = self[x, y]
            }
        }
        
        return points
    }
    
    /// All the cells in row `y`, from left to right.
    public func row(at y: Int) -> [T] {
        var values = [T]()
        for x in 0..<columns {
            values.append(self[x,y])
        }
        return values
    }
    
    /// All the cells in column `x`, from top to bottom.
    public func column(at x: Int) -> [T] {
        var values = [T]()
        for y in 0..<rows {
            values.append(self[x,y])
        }
        return values
    }
}

extension Grid where T == String {
    /// The position of the first cell (in reading order) holding `value`, or `nil` if there isn't one.
    public func point(for value: String) -> Point? {
        guard let index = items.firstIndex(of: value) else { return nil }
        return point(for: index)
    }
}

extension Grid where T == [String] {
    /// Creates a grid from lines of text where each cell is a one-element array holding one character.
    ///
    /// The width is taken from the first line, so every line should be the same length.
    public init(_ input: [String]) {
        var items = [[String]]()
        
        for line in input {
            line.forEach { items.append([String($0)]) }
        }
        
        self.columns = input[0].count
        self.items = items
    }
}

extension Grid where T == String {
    /// Creates a grid from lines of text, with one single-character string per cell.
    ///
    /// The width is taken from the first line, so every line should be the same length.
    ///
    /// ```swift
    /// let grid: Grid<String> = Grid(["ab", "cd"])
    /// grid[1, 0]   // "b"
    /// grid[0, 1]   // "c"
    /// ```
    public init(_ input: [String]) {
        var items = [String]()

        for line in input {
            line.forEach { items.append(String($0)) }
        }

        self.columns = input[0].count
        self.items = items
    }

    /// Creates a grid from lines of text that may be ragged, forcing every row to be `size.x` wide.
    ///
    /// Short lines are padded with spaces and long lines are cut off. The number of rows is the number of
    /// lines in `input`; `size.y` is not used.
    public init(_ input: [String], size: Point) {
        var items = [String]()
        
        for line in input {
            for i in 0..<size.x {
                if i < line.count {
                    items.append(String(line[i]))
                } else {
                    items.append(" ")
                }
            }
        }
        
        self.columns = size.x
        self.items = items
    }
}

extension Grid where T == String {
    /// Creates a grid of the given size with every cell set to `fill`.
    ///
    /// ```swift
    /// let blank = Grid(size: Point(3, 2), fill: ".")   // 3 columns, 2 rows of "."
    /// ```
    public init(size: Point, fill: String) {
        self.columns = size.x
        self.items = Array(repeating: fill, count: size.x * size.y)
    }
}

extension Grid where T == Int {
    /// Creates a grid from lines of digits, one `Int` (0–9) per character.
    ///
    /// Traps if a line contains anything other than digits.
    ///
    /// ```swift
    /// let grid: Grid<Int> = Grid(["12", "34"])
    /// grid[1, 1]   // 4
    /// ```
    public init(_ input: [String]) {
        var items = [Int]()
        
        for line in input {
            line.forEach { items.append(Int(String($0))!) }
        }
        
        self.columns = input[0].count
        self.items = items
    }
}

// MARK: - Path finding on text grids
extension Grid where T == String {
    /// The shortest route from `start` to `end` moving up, down, left and right, where every step costs 1.
    ///
    /// A step is only allowed onto a cell whose value is in `emptyBlocks`, so `end` must be one too.
    ///
    /// - Returns: The cells to walk through, **excluding** `start` and **including** `end`. It is empty when
    ///   there is no route or when `start == end`.
    ///
    /// ```swift
    /// let maze: Grid<String> = Grid(["..#",
    ///                                "#.#",
    ///                                "#.."])
    /// maze.routeTo(start: Point(0, 0), end: Point(2, 2), emptyBlocks: ["."])
    /// // [(1,0), (1,1), (1,2), (2,2)]
    /// ```
    public func routeTo(start: Point, end: Point, emptyBlocks: [String]) -> [Point] {
        let queue = PriorityQueue<Point>()
        queue.enqueue(start, priority: 0)
        var cameFrom = [Point: Point]()
        var costSoFar = [Point: Int]()
        costSoFar[start] = 0
        
        // calculate shortest path
        while !queue.isEmpty {
            // Using a priority queue means we always pick the next cheapest value
            let current = queue.dequeue()!
            if current == end {
                break   // exit early
            }
            
            for next in current.cardinalNeighbors(max: bottomRight) {
                guard emptyBlocks.contains(self[next]) else { continue }
                let newCost = costSoFar[current, default: 0] + 1
                if newCost < costSoFar[next, default: Int.max] {
                    costSoFar[next] = newCost
                    queue.enqueue(next, priority: newCost)
                    cameFrom[next] = current
                }
            }
        }
        
        var path = [end]
        var next = end
        while let check = cameFrom[next] {
            next = check
            path.append(next)
        }
        path = path.dropLast()
        return path.reversed()
    }
    
    /// The lowest total cost of getting from `start` to `end` moving up, down, left and right (Dijkstra's algorithm).
    ///
    /// - Parameters:
    ///   - calculateScore: The cost of stepping **onto** a cell. The starting cell is free.
    ///   - canEnter: Whether a cell can be stepped onto at all, for example to block walls.
    /// - Returns: The total cost, or `-1` if `end` can't be reached.
    ///
    /// ```swift
    /// let maze: Grid<String> = Grid(["..#",
    ///                                "#.#",
    ///                                "#.."])
    /// maze.dijkstra(start: Point(0, 0), end: Point(2, 2),
    ///               calculateScore: { _ in 1 },
    ///               canEnter: { maze[$0] == "." })   // 4
    /// ```
    public func dijkstra(start: Point, end: Point, calculateScore: (Point) -> Int, canEnter: (Point) -> Bool) -> Int {
        dijkstra(start: start, end: end, maxPoint: bottomRight, calculateScore: calculateScore, canEnter: canEnter)
    }
    
    /// Like ``dijkstra(start:end:calculateScore:canEnter:)`` but with an explicit search area.
    ///
    /// Based on https://www.redblobgames.com/pathfinding/a-star/introduction.html
    ///
    /// - Parameters:
    ///   - maxPoint: The exclusive bounds of the search area. Cells at or beyond it are never visited.
    ///   - shouldDrawPath: When `true`, prints the grid with the route marked by `"O"`. Useful for debugging.
    public func dijkstra(start: Point, end: Point, maxPoint: Point, shouldDrawPath: Bool = false, calculateScore: (Point) -> Int, canEnter: (Point) -> Bool) -> Int {
        let queue = PriorityQueue<Point>()
        queue.enqueue(start, priority: 0)
        var cameFrom = [Point: Point]()
        var costSoFar = [Point: Int]()
        costSoFar[start] = 0
        
        // calculate shortest path
        while !queue.isEmpty {
            // Using a priority queue means we always pick the next cheapest value
            let current = queue.dequeue()!
            if current == end {
                break   // exit early
            }
            
            for next in current.cardinalNeighbors(max: maxPoint) {
                guard canEnter(next) else { continue }
                let newCost = costSoFar[current, default: 0] + calculateScore(next)
                if newCost < costSoFar[next, default: Int.max] {
                    costSoFar[next] = newCost
                    queue.enqueue(next, priority: newCost)
                    cameFrom[next] = current
                }
            }
        }
        
        // Draw Path
        if shouldDrawPath {
            drawCalculatedPath(end, &cameFrom)
        }
        
        return costSoFar[end, default: -1]
    }
    
    /// Dijkstra's algorithm where you decide which cells can be reached from each cell.
    ///
    /// - Parameters:
    ///   - nextOptions: Called with the cell visited **before** the current one and the current cell, and returns
    ///     the cells reachable next. For the starting cell the previous cell is `Point.zero`. Use it for
    ///     rules such as "can't turn" or "must move at least three steps".
    ///   - calculateScore: The cost of stepping onto a cell.
    ///   - canEnter: Whether a cell can be stepped onto at all. The cells returned by `nextOptions` aren't checked
    ///     against the grid's bounds, so this must also reject cells outside the grid before looking them up.
    /// - Returns: The total cost, or `-1` if `end` can't be reached.
    public func dijkstra(start: Point, end: Point, shouldDrawPath: Bool = false, calculateScore: (Point) -> Int, canEnter: (Point) -> Bool, nextOptions: (Point, Point) -> [Point]) -> Int {
        let queue = PriorityQueue<Point>()
        queue.enqueue(start, priority: 0)
        var cameFrom = [Point: Point]()
        var costSoFar = [Point: Int]()
        costSoFar[start] = 0
        
        // calculate shortest path
        while !queue.isEmpty {
            // Using a priority queue means we always pick the next cheapest value
            let current = queue.dequeue()!
            if current == end {
                break   // exit early
            }
            
            for next in nextOptions(cameFrom[current, default: .zero], current) {
                guard canEnter(next) else { continue }
                let newCost = costSoFar[current, default: 0] + calculateScore(next)
                if newCost < costSoFar[next, default: Int.max] {
                    costSoFar[next] = newCost
                    queue.enqueue(next, priority: newCost)
                    cameFrom[next] = current
                }
            }
        }
        
        // Draw Path
        if shouldDrawPath {
            drawCalculatedPath(end, &cameFrom)
        }
        
        return costSoFar[end, default: -1]
    }
    
    /// One entry in the queue of the 3D `dijkstra` search: where it came from, where it is, what it cost
    /// to get there and the full list of steps taken.
    public struct DijkstraCacheItem<E: Hashable>: Hashable {
        public let previous: E
        public let value: E
        public let costSoFar: Int
        public let history: [E]
        public init(previous: E, value: E, costSoFar: Int, history: [E]) {
            self.previous = previous
            self.value = value
            self.costSoFar = costSoFar
            self.history = history
        }
    }
    
    /// Dijkstra's algorithm over 3D positions, using this grid only as the type to attach it to.
    ///
    /// - Parameters:
    ///   - calculateScore: The cost of moving from the first vector to the second.
    ///   - canEnter: Whether a position can be entered.
    ///   - nextOptions: Given the previous and current positions, the positions that can be reached next.
    /// - Returns: The lowest cost found **minus one**, which is what the searches written against it expect.
    ///   If `end` can't be reached the result is `Int.max - 1`.
    public func dijkstra(
        start: Vector,
        end: Vector,
        calculateScore: (Vector, Vector) -> Int,
        canEnter: (Vector) -> Bool,
        nextOptions: (Vector, Vector) -> [Vector]
    ) -> Int {
        let queue = PriorityQueue<DijkstraCacheItem<Vector>>()
        queue.enqueue(DijkstraCacheItem(previous: start, value: start, costSoFar: 0, history: [start]), priority: 0)
        var cameFrom = [Vector: Vector]()
        var finalCost = Int.max
        
        // calculate shortest path
        while !queue.isEmpty {
            // Using a priority queue means we always pick the next cheapest value
            let current = queue.dequeue()!
            if current.value == end {
                finalCost = min(finalCost, current.costSoFar)
                break
            }
            
            guard finalCost == Int.max || current.costSoFar < finalCost else { continue }
            let from = current.previous
            for next in nextOptions(from, current.value) {
                guard canEnter(next) else { continue }
                let cost = calculateScore(current.value, next)
                let newCost = current.costSoFar + cost
                queue.enqueue(DijkstraCacheItem(previous: current.value, value: next, costSoFar: newCost, history: current.history + [next]), priority: newCost)
                cameFrom[next] = current.value
            }
        }
        
        return finalCost-1
    }
    
    /// Dijkstra's algorithm that also returns the route taken.
    ///
    /// - Returns: The route from `start` to `end`, **including both**, and the lowest cost found for every cell
    ///   that was reached. If `end` can't be reached the route is just `[end]`.
    public func dijkstraPath(start: Point, end: Point, calculateScore: (Point) -> Int, canEnter: (Point) -> Bool) -> ([Point], [Point: Int]) {
        let queue = PriorityQueue<Point>()
        queue.enqueue(start, priority: 0)
        var cameFrom = [Point:Point]()
        var costSoFar = [Point: Int]()
        costSoFar[start] = 0
        
        // calculate shortest path
        while !queue.isEmpty {
            // Using a priority queue means we always pick the next cheapest value
            let current = queue.dequeue()!
            if current == end {
                break   // exit early
            }
            
            for next in current.cardinalNeighbors(max: bottomRight) {
                guard canEnter(next) else { continue }
                let newCost = costSoFar[current, default: 0] + calculateScore(next)
                if newCost < costSoFar[next, default: Int.max] {
                    costSoFar[next] = newCost
                    queue.enqueue(next, priority: newCost)
                    cameFrom[next] = current
                }
            }
        }
        
        var path = [Point]()
        var current: Point? = end
        while current != nil {
            path.append(current!)
            current = cameFrom[current!]
        }
        
        return (path.reversed(), costSoFar)
    }
    
    /// Dijkstra's algorithm where the cost of a step can depend on the step before it, such as a penalty for turning.
    ///
    /// Every cell inside `maxPoint` can be entered.
    ///
    /// - Parameters:
    ///   - maxPoint: The exclusive bounds of the search area.
    ///   - shouldDrawPath: When `true`, prints the route. Useful for debugging.
    ///   - calculateScore: Called with the cell visited before the current one (`nil` at the start), the current
    ///     cell and the cell about to be entered. Returns the cost of that step.
    /// - Returns: The total cost, or `-1` if `end` can't be reached.
    public func dijkstra(start: Point, end: Point, maxPoint: Point, shouldDrawPath: Bool = false, calculateScore: (Point?, Point, Point) -> Int) -> Int {
        let queue = PriorityQueue<Point>()
        queue.enqueue(start, priority: 0)
        var cameFrom = [Point:Point]()
        var costSoFar = [Point: Int]()
        costSoFar[start] = 0
        
        // calculate shortest path
        while !queue.isEmpty {
            // Using a priority queue means we always pick the next cheapest value
            let current = queue.dequeue()!
            if current == end {
                break   // exit early
            }
            
            for next in current.cardinalNeighbors(max: maxPoint) {
                let newCost = costSoFar[current, default: 0] + calculateScore(cameFrom[current], current, next)
                if newCost < costSoFar[next, default: Int.max] {
                    costSoFar[next] = newCost
                    queue.enqueue(next, priority: newCost)
                    cameFrom[next] = current
                }
            }
        }
        
        // Draw Path
        if shouldDrawPath {
            drawCalculatedPath(end, &cameFrom)
        }
        
        return costSoFar[end, default: -1]
    }
    
    func drawCalculatedPath(_ end: Point, _ cameFrom: inout [Point : Point]) {
        var grid = self
        var current: Point? = end
        while current != nil {
            grid[current!] = "O"
            current = cameFrom[current!]
        }
        grid.draw()
    }
    
    /// The lowest total cost from `start` to `end` over the whole grid, where `calculateScore` gives the cost of stepping onto a cell.
    ///
    /// - Note: The heuristic added to each step is the distance between the two neighbouring cells (always 1), not the
    ///   distance to `end`, so in practice this searches like Dijkstra's algorithm.
    /// - Returns: The total cost, or `-1` if `end` can't be reached.
    public func aStar(start: Point, end: Point, calculateScore: (Point) -> Int) -> Int {
        aStar(start: start, end: end, maxPoint: bottomRight, calculateScore: calculateScore)
    }
    
    /// Like ``aStar(start:end:calculateScore:)`` with an explicit exclusive search area `maxPoint`.
    public func aStar(start: Point, end: Point, maxPoint: Point, calculateScore: (Point) -> Int) -> Int {
        let queue = PriorityQueue<Point>()
        queue.enqueue(start, priority: 0)
        var cameFrom = [Point:Point]()
        var costSoFar = [Point: Int]()
        costSoFar[start] = 0
        
        while !queue.isEmpty {
            let current = queue.dequeue()!
            if current == end {
                break
            }
            
            for next in current.cardinalNeighbors(max: maxPoint) {
                let newCost = costSoFar[current, default: 0] + calculateScore(next)
                if newCost < costSoFar[next, default: Int.max] {
                    costSoFar[next] = newCost
                    queue.enqueue(next, priority: newCost + current.manhattanDistance(to: next))
                    cameFrom[next] = current
                }
            }
        }
        
        return costSoFar[end, default: -1]
    }
    
    /// Like the `aStar` search with a `maxPoint`, but the cost closure is given the cell being left and the cell being entered.
    public func aStar(start: Point, end: Point, maxPoint: Point, calculateScore: (Point, Point) -> Int) -> Int {
        let queue = PriorityQueue<Point>()
        queue.enqueue(start, priority: 0)
        var cameFrom = [Point:Point]()
        var costSoFar = [Point: Int]()
        costSoFar[start] = 0
        
        while !queue.isEmpty {
            let current = queue.dequeue()!
            if current == end {
                break
            }
            
            for next in current.cardinalNeighbors(max: maxPoint) {
                let newCost = costSoFar[current, default: 0] + calculateScore(current, next)
                if newCost < costSoFar[next, default: Int.max] {
                    costSoFar[next] = newCost
                    queue.enqueue(next, priority: newCost + current.manhattanDistance(to: next))
                    cameFrom[next] = current
                }
            }
        }
        
        return costSoFar[end, default: -1]
    }
    
    /// Like ``aStar(start:end:calculateScore:)`` but the cost is given the cell visited before the current one
    /// (`nil` at the start), the current cell and the cell about to be entered.
    public func aStar(start: Point, end: Point, maxPoint: Point, calculateScore: (Point?, Point, Point) -> Int) -> Int {
        let queue = PriorityQueue<Point>()
        queue.enqueue(start, priority: 0)
        var cameFrom = [Point:Point]()
        var costSoFar = [Point: Int]()
        costSoFar[start] = 0
        
        while !queue.isEmpty {
            let current = queue.dequeue()!
            if current == end {
                break
            }
            
            for next in current.cardinalNeighbors(max: maxPoint) {
                let newCost = costSoFar[current, default: 0] + calculateScore(cameFrom[current], current, next)
                if newCost < costSoFar[next, default: Int.max] {
                    costSoFar[next] = newCost
                    queue.enqueue(next, priority: newCost + current.manhattanDistance(to: next))
                    cameFrom[next] = current
                }
            }
        }
        
        return costSoFar[end, default: -1]
    }
}

// MARK: - Path finding on number grids
extension Grid where T == Int {
    /// The lowest total cost of getting from `start` to `end` moving up, down, left and right (Dijkstra's algorithm).
    ///
    /// Every cell can be entered. `calculateScore` gives the cost of stepping onto a cell, which for a grid of
    /// digits is usually the digit itself.
    ///
    /// - Returns: The total cost, or `-1` if `end` can't be reached.
    ///
    /// ```swift
    /// let risk: Grid<Int> = Grid(["119",
    ///                             "191",
    ///                             "111"])
    /// risk.dijkstra(start: Point(0, 0), end: Point(2, 2), calculateScore: { risk[$0] })   // 4
    /// ```
    public func dijkstra(start: Point, end: Point, calculateScore: (Point) -> Int) -> Int {
        dijkstra(start: start, end: end, maxPoint: bottomRight, calculateScore: calculateScore)
    }

    /// Like ``dijkstra(start:end:calculateScore:)`` but with an explicit exclusive search area `maxPoint`.
    ///
    /// Based on https://www.redblobgames.com/pathfinding/a-star/introduction.html
    ///
    /// - Parameter shouldDrawPath: When `true`, prints the cells on the route. Useful for debugging.
    public func dijkstra(start: Point, end: Point, maxPoint: Point, shouldDrawPath: Bool = false, calculateScore: (Point) -> Int) -> Int {
        let queue = PriorityQueue<Point>()
        queue.enqueue(start, priority: 0)
        var cameFrom = [Point:Point]()
        var costSoFar = [Point: Int]()
        costSoFar[start] = 0
        
        // calculate shortest path
        while !queue.isEmpty {
            // Using a priority queue means we always pick the next cheapest value
            let current = queue.dequeue()!
            if current == end {
                break   // exit early
            }
            
            for next in current.cardinalNeighbors(max: maxPoint) {
                let newCost = costSoFar[current, default: 0] + calculateScore(next)
                if newCost < costSoFar[next, default: Int.max] {
                    costSoFar[next] = newCost
                    queue.enqueue(next, priority: newCost)
                    cameFrom[next] = current
                }
            }
        }
        
        // Draw Path
        if shouldDrawPath {
            drawCalculatedPath(end, &cameFrom)
        }
        
        return costSoFar[end, default: -1]
    }
    
    /// Dijkstra's algorithm where the cost of a step can depend on the step before it, such as a penalty for turning.
    ///
    /// Every cell inside `maxPoint` can be entered.
    ///
    /// - Parameters:
    ///   - maxPoint: The exclusive bounds of the search area.
    ///   - shouldDrawPath: When `true`, prints the route. Useful for debugging.
    ///   - calculateScore: Called with the cell visited before the current one (`nil` at the start), the current
    ///     cell and the cell about to be entered. Returns the cost of that step.
    /// - Returns: The total cost, or `-1` if `end` can't be reached.
    public func dijkstra(start: Point, end: Point, maxPoint: Point, shouldDrawPath: Bool = false, calculateScore: (Point?, Point, Point) -> Int) -> Int {
        let queue = PriorityQueue<Point>()
        queue.enqueue(start, priority: 0)
        var cameFrom = [Point:Point]()
        var costSoFar = [Point: Int]()
        costSoFar[start] = 0
        
        // calculate shortest path
        while !queue.isEmpty {
            // Using a priority queue means we always pick the next cheapest value
            let current = queue.dequeue()!
            if current == end {
                break   // exit early
            }
            
            for next in current.cardinalNeighbors(max: maxPoint) {
                let newCost = costSoFar[current, default: 0] + calculateScore(cameFrom[current], current, next)
                if newCost < costSoFar[next, default: Int.max] {
                    costSoFar[next] = newCost
                    queue.enqueue(next, priority: newCost)
                    cameFrom[next] = current
                }
            }
        }
        
        // Draw Path
        if shouldDrawPath {
            drawCalculatedPath(end, &cameFrom)
        }
        
        return costSoFar[end, default: -1]
    }
    
    func drawCalculatedPath(_ end: Point, _ cameFrom: inout [Point : Point]) {
        var path = [Point]()
        var current: Point? = end
        while current != nil {
            if let point = current, let next = cameFrom[point] {
                path.append(next)
                current = next
            } else {
                current = nil
            }
        }

        path.reversed().forEach { print($0) }
    }
    
    /// The lowest total cost from `start` to `end` over the whole grid, where `calculateScore` gives the cost of stepping onto a cell.
    ///
    /// - Note: The heuristic added to each step is the distance between the two neighbouring cells (always 1), not the
    ///   distance to `end`, so in practice this searches like Dijkstra's algorithm.
    /// - Returns: The total cost, or `-1` if `end` can't be reached.
    public func aStar(start: Point, end: Point, calculateScore: (Point) -> Int) -> Int {
        aStar(start: start, end: end, maxPoint: bottomRight, calculateScore: calculateScore)
    }
    
    /// Like ``aStar(start:end:calculateScore:)`` with an explicit exclusive search area `maxPoint`.
    public func aStar(start: Point, end: Point, maxPoint: Point, calculateScore: (Point) -> Int) -> Int {
        let queue = PriorityQueue<Point>()
        queue.enqueue(start, priority: 0)
        var cameFrom = [Point:Point]()
        var costSoFar = [Point: Int]()
        costSoFar[start] = 0
        
        while !queue.isEmpty {
            let current = queue.dequeue()!
            if current == end {
                break
            }
            
            for next in current.cardinalNeighbors(max: maxPoint) {
                let newCost = costSoFar[current, default: 0] + calculateScore(next)
                if newCost < costSoFar[next, default: Int.max] {
                    costSoFar[next] = newCost
                    queue.enqueue(next, priority: newCost + current.manhattanDistance(to: next))
                    cameFrom[next] = current
                }
            }
        }
        
        return costSoFar[end, default: -1]
    }
    
    /// Like the `aStar` search with a `maxPoint`, but the cost closure is given the cell being left and the cell being entered.
    public func aStar(start: Point, end: Point, maxPoint: Point, calculateScore: (Point, Point) -> Int) -> Int {
        let queue = PriorityQueue<Point>()
        queue.enqueue(start, priority: 0)
        var cameFrom = [Point:Point]()
        var costSoFar = [Point: Int]()
        costSoFar[start] = 0
        
        while !queue.isEmpty {
            let current = queue.dequeue()!
            if current == end {
                break
            }
            
            for next in current.cardinalNeighbors(max: maxPoint) {
                let newCost = costSoFar[current, default: 0] + calculateScore(current, next)
                if newCost < costSoFar[next, default: Int.max] {
                    costSoFar[next] = newCost
                    queue.enqueue(next, priority: newCost + current.manhattanDistance(to: next))
                    cameFrom[next] = current
                }
            }
        }
        
        return costSoFar[end, default: -1]
    }
}

/// Two grids are equal when their cells are equal; `columns` is not compared.
extension Grid: Equatable {
    public static func == (lhs: Grid<T>, rhs: Grid<T>) -> Bool {
        lhs.items == rhs.items
    }
}

// MARK: - Drawing
extension Grid {
    /// Prints the grid to the console, one row per line.
    public func draw() {
        for y in (0..<items.count/columns) {
            var row = ""
            for x in (0..<columns) {
                row += "\(self[x,y])"
            }
            print(row)
        }
    }
    
    /// Prints the grid with every cell in `points` shown as `value`, without changing the grid.
    public func draw(with points: [Point], value: String) {
        for y in (0..<items.count/columns) {
            var row = ""
            for x in (0..<columns) {
                if points.contains(Point(x, y)) {
                    row += value
                } else {
                    row += "\(self[x,y])"
                }
            }
            print(row)
        }
    }
    
    /// Prints the grid with the last row first, which suits grids where `y` increases upwards.
    public func drawUpsidedown() {
        for i in (1...rows) {
            let y = rows - i
            var row = ""
            for x in (0..<columns) {
                row += "\(self[x,y])"
            }
            print(row)
        }
    }
    
    /// Prints a `Grid<Bool>` using `on` for `true` cells and `off` for `false` cells, followed by a blank line.
    ///
    /// Does nothing if the grid doesn't hold `Bool` values.
    public func drawForBool(on: String = "#", off: String = ".") {
        guard let grid = self as? Grid<Bool> else { return }
        for y in (0..<items.count/columns) {
            var row = ""
            for x in (0..<columns) {
                row += "\(grid[x,y] ? on : off)"
            }
            print(row)
        }
        print()
    }
}

extension Grid {
    // The in-place layer-by-layer rotation below is adapted from a Stack Overflow answer by Jack
    // (CC BY-SA 4.0, retrieved 2025-12-12).
    /// A copy of the grid turned a quarter turn counter-clockwise, so the top row becomes the left column
    /// (read bottom to top). The grid must be square.
    ///
    /// ```swift
    /// let grid: Grid<String> = Grid(["ab",
    ///                                "cd"])
    /// grid.rotateCounterClockwise()   // "bd" / "ac"
    /// ```
    public func rotateCounterClockwise() -> Self {
        precondition(columns == rows, "Grid must be square to rotate")
        var grid = self

        let size = columns
        let layerCount = size / 2
        
        for layer in 0..<layerCount {
            let first = layer
            let last = size - first - 1
            
            for element in first..<last {
                let offset = element - first
                let top = self[first, element]
                let rightSide = self[element, last]
                let bottom = self[last, last-offset]
                let leftSize = self[last-offset, first]

                grid[first, element] = leftSize
                grid[element, last] = top
                grid[last, last-offset] = rightSide
                grid[last-offset, first] = bottom
            }
        }

        return grid
    }

    /// A copy of the grid with the rows in reverse order (a mirror image top to bottom). The grid must be square.
    ///
    /// ```swift
    /// let grid: Grid<String> = Grid(["ab",
    ///                                "cd"])
    /// grid.flipVertically()   // "cd" / "ab"
    /// ```
    public func flipVertically() -> Self {
        precondition(columns == rows, "Grid must be square to flip")
        var grid = self

        let size = columns
        let layerCount = size / 2

        for layer in 0..<layerCount {
            let first = layer
            let last = size - first - 1

            for element in first..<last {
                let offset = element - first
                let top = self[element, first]
                let rightSide = self[last, element]
                let bottom = self[last-offset, last]
                let leftSize = self[first, last-offset]

                grid[first, element] = leftSize
                grid[element, last] = top
                grid[last, last-offset] = rightSide
                grid[last-offset, first] = bottom
            }
        }

        return grid
    }
}

/// - Important: Reading `description` or `debugDescription` **prints the grid** with ``Grid/draw()`` and
///   returns an empty string, so `print(grid)` and the debugger show the grid on separate lines.
extension Grid: CustomStringConvertible, CustomDebugStringConvertible {
    public var description: String {
        draw()
        return ""
    }

    public var debugDescription: String {
        draw()
        return ""
    }
}
