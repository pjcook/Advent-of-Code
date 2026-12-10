import StandardLibraries

/// Day 9 of Advent of Code 2026.
///
/// Awaiting a solution: this is a placeholder template and both parts currently return `0`.
public struct Day9 {
    public init() {}

    /// Part 1: not yet solved.
    public func part1(_ input: [String]) -> Int {
        calculateCost(grid: partiallySolveGrid(for: input))
    }

    /// Part 2: not yet solved.
    public func part2(_ input: [String]) -> Int {
        var solver = LoopSolver(Circuitboard(input))
        guard let result = solver.solve() else {
            return -1
        }

        return calculateCost(grid: result)
    }
    public func calculateCost(_ input: [String]) -> Int {
        let grid = Circuitboard(input)
        return calculateCost(grid: grid)
    }

    func calculateCost(grid: Circuitboard) -> Int {
        grid.items.enumerated().reduce(0) {
            $0 + cost(for: $1.element, at: grid.point(for: $1.offset))
        }
    }
}

extension Day9 {
    func partiallySolveGrid(for input: [String]) -> Circuitboard {
        var grid = Circuitboard(input)
        var previousGrid = grid

        mainLoop: while true {
            for y in (0..<grid.rows) {
                for x in (0..<grid.columns) {
                    solvePartially(at: Point(x,y), in: &grid)
                }
            }
            if grid == previousGrid {
                break mainLoop
            }
            previousGrid = grid
        }

        return grid
    }

    func solvePartially(at: Point, in grid: inout Circuitboard) {
        let tile = grid[at]
        guard tile == .damage else { return }

        let up = grid.item(for: at.up()) ?? .obstruction
        let down = grid.item(for: at.down()) ?? .obstruction
        let left = grid.item(for: at.left()) ?? .obstruction
        let right = grid.item(for: at.right()) ?? .obstruction

        // horizontal
        if (left.isOpenRight && right.isOpenLeft) || (up.isNotOpenDown && down.isNotOpenUp) {
            grid[at] = .horizontal
        }

        // vertical
        if (up.isOpenDown && down.isOpenUp) || (left.isNotOpenRight && right.isNotOpenLeft) {
            grid[at] = .vertical
        }

        // top left
        if (down.isOpenUp && right.isOpenLeft) || (up.isNotOpenDown && left.isNotOpenRight) {
            grid[at] = .tl
        }

        // top right
        if (down.isOpenUp && left.isOpenRight) || (up.isNotOpenDown && right.isNotOpenLeft) {
            grid[at] = .tr
        }

        // bottom left
        if (up.isOpenDown && right.isOpenLeft) || (down.isNotOpenUp && left.isNotOpenRight) {
            grid[at] = .bl
        }

        // bottom right
        if (up.isOpenDown && left.isOpenRight) || (down.isNotOpenUp && right.isNotOpenLeft) {
            grid[at] = .br
        }
    }
}

extension Day9 {
    typealias Circuitboard = Grid<Tile>

    enum Tile: String, Hashable, CustomStringConvertible {
        case obstruction = "#"
        case damage = "."
        case vertical = "|"
        case horizontal = "-"
        case tl = "F" // top left
        case tr = "7" // top right
        case bl = "L" // bottom left
        case br = "J" // bottom right

        var microsecondsToPrint: Int {
            switch self {
                case .vertical: 2
                case .horizontal: 3
                case .tl: 5
                case .tr: 7
                case .bl: 11
                case .br: 13
                default: 0
            }
        }

        var pointsUp: Bool? {
            switch self {
                case .vertical, .bl, .br: true
                case .horizontal, .tl, .tr: false
                default: nil
            }
        }

        var pointsDown: Bool? {
            switch self {
                case .vertical, .tl, .tr: true
                case .horizontal, .bl, .br: false
                default: nil
            }
        }

        var pointsLeft: Bool? {
            switch self {
                case .horizontal, .tr, .br: true
                case .vertical, .tl, .bl: false
                default: nil
            }
        }

        var pointsRight: Bool? {
            switch self {
                case .horizontal, .tl, .bl: true
                case .vertical, .br, .tr: false
                default: nil
            }
        }

        var isOpenUp: Bool {
            switch self {
                case .br, .bl, .vertical: true
                default: false
            }
        }

        var isOpenDown: Bool {
            switch self {
                case .tl, .tr, .vertical: true
                default: false
            }
        }

        var isOpenLeft: Bool {
            switch self {
                case .tr, .br, .horizontal: true
                default: false
            }
        }

        var isOpenRight: Bool {
            switch self {
                case .tl, .bl, .horizontal: true
                default: false
            }
        }

        var isNotOpenUp: Bool {
            switch self {
                case .tl, .tr, .horizontal, .obstruction: true
                default: false
            }
        }

        var isNotOpenDown: Bool {
            switch self {
                case .bl, .br, .horizontal, .obstruction: true
                default: false
            }
        }

        var isNotOpenLeft: Bool {
            switch self {
                case .tl, .bl, .vertical, .obstruction: true
                default: false
            }
        }

        var isNotOpenRight: Bool {
            switch self {
                case .tr, .br, .vertical, .obstruction: true
                default: false
            }
        }

        var description: String {
            self.rawValue
        }
    }

    func multiplicationFactor(position: Point) -> Int {
        1 + position.y + position.x * 1000
    }

    func cost(for tile: Tile, at position: Point) -> Int {
        tile.microsecondsToPrint * multiplicationFactor(position: position)
    }
}

extension Grid where T == Day9.Tile {
    /// Creates a grid from lines of text, with one single-character string per cell.
    ///
    /// The width is taken from the first line, so every line should be the same length.
    ///
    /// ```swift
    /// let grid: Grid<String> = Grid(["ab", "cd"])
    /// grid[1, 0]   // "b"
    /// grid[0, 1]   // "c"
    /// ```
    init(_ input: [String]) {
        var items = [Day9.Tile]()

        for line in input {
            line.forEach { items.append(Day9.Tile(rawValue: String($0))!) }
        }

        self.init(columns: input[0].count, items: items)
    }
}
