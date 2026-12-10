import StandardLibraries

/// Day 9 of Advent of Code 2026: Peaceful Parlor.
///
/// The input is a sketch of a circuit board. Each cell is an obstruction (`#`), a damaged trace (`.`)
/// or a trace shaped like `|`, `-`, `F`, `7`, `L` or `J`. Every trace connects in exactly two
/// directions.
///
/// Part 1 deduces as many damaged traces as possible using only local rules (see
/// ``partiallySolveGrid(for:)``) and adds up the print time of the traces it knows about.
///
/// Part 2 repairs **every** damaged trace so that all the traces form one closed loop. That is a
/// search problem, so it is handled by ``LoopSolver``. Both parts then price the board with
/// ``calculateCost(grid:)``.
public struct Day9 {
    public init() {}

    /// Part 1: the print time of the board after deducing every damaged trace that has only one
    /// possible shape.
    public func part1(_ input: [String]) -> Int {
        calculateCost(grid: partiallySolveGrid(for: input))
    }

    /// Part 2: the print time of the board once every damaged trace is repaired so that the traces
    /// form a single closed loop.
    ///
    /// - Returns: The print time, or `-1` if the board can't be made into a single loop.
    public func part2(_ input: [String]) -> Int {
        var solver = LoopSolver(Circuitboard(input))
        guard let result = solver.solve() else {
            return -1
        }

        return calculateCost(grid: result)
    }

    /// The print time of a board given as lines of text, counting only the traces already on it.
    public func calculateCost(_ input: [String]) -> Int {
        let grid = Circuitboard(input)
        return calculateCost(grid: grid)
    }

    /// The print time of a board: the sum of ``cost(for:at:)`` over every cell.
    ///
    /// Obstructions and damaged traces take no time to print, so they add nothing.
    func calculateCost(grid: Circuitboard) -> Int {
        grid.items.enumerated().reduce(0) {
            $0 + cost(for: $1.element, at: grid.point(for: $1.offset))
        }
    }
}

// MARK: - Part 1: local deductions
extension Day9 {
    /// Fills in every damaged trace whose shape is forced by the cells around it.
    ///
    /// The whole board is swept repeatedly, because fixing one trace can fix its neighbours, until a
    /// sweep changes nothing.
    ///
    /// ```
    /// ...#..        F-7#F7
    /// ......        L.....
    /// F...F.   →    F..JF.
    /// L..7..        L..7..
    /// ......        F.....
    /// ...#..        L-J#LJ
    /// ```
    func partiallySolveGrid(for input: [String]) -> Circuitboard {
        var grid = Circuitboard(input)
        var previousGrid = grid

        repeat {
            previousGrid = grid
            for y in 0..<grid.rows {
                for x in 0..<grid.columns {
                    solvePartially(at: Point(x, y), in: &grid)
                }
            }
        } while grid != previousGrid

        return grid
    }

    /// Replaces the damaged trace at `point` with a shape if its neighbours leave only that shape.
    ///
    /// A shape is forced when either:
    /// - both of its connections are demanded by neighbours that open towards this cell, or
    /// - both of the directions it must *not* use are blocked by neighbours (or the board's edge)
    ///   that don't open towards this cell. Two connections are always left, so those must be used.
    ///
    /// Cells that aren't damaged, and damaged cells that aren't forced yet, are left alone.
    func solvePartially(at point: Point, in grid: inout Circuitboard) {
        guard grid[point] == .damage else { return }

        // Beyond the edge of the board behaves like an obstruction.
        let up = grid.item(for: point.up()) ?? .obstruction
        let down = grid.item(for: point.down()) ?? .obstruction
        let left = grid.item(for: point.left()) ?? .obstruction
        let right = grid.item(for: point.right()) ?? .obstruction

        // horizontal
        if (left.isOpenRight && right.isOpenLeft) || (up.isNotOpenDown && down.isNotOpenUp) {
            grid[point] = .horizontal
        }

        // vertical
        if (up.isOpenDown && down.isOpenUp) || (left.isNotOpenRight && right.isNotOpenLeft) {
            grid[point] = .vertical
        }

        // top left
        if (down.isOpenUp && right.isOpenLeft) || (up.isNotOpenDown && left.isNotOpenRight) {
            grid[point] = .tl
        }

        // top right
        if (down.isOpenUp && left.isOpenRight) || (up.isNotOpenDown && right.isNotOpenLeft) {
            grid[point] = .tr
        }

        // bottom left
        if (up.isOpenDown && right.isOpenLeft) || (down.isNotOpenUp && left.isNotOpenRight) {
            grid[point] = .bl
        }

        // bottom right
        if (up.isOpenDown && left.isOpenRight) || (down.isNotOpenUp && right.isNotOpenLeft) {
            grid[point] = .br
        }
    }
}

// MARK: - Tiles and printing cost
extension Day9 {
    /// A circuit board: a grid of tiles.
    typealias Circuitboard = Grid<Tile>

    /// One cell of the board, with the character used for it in the puzzle input.
    enum Tile: String, Hashable, CustomStringConvertible {
        case obstruction = "#"
        /// A trace whose shape isn't known yet.
        case damage = "."
        case vertical = "|"
        case horizontal = "-"
        case tl = "F" // connects down and right (top left corner)
        case tr = "7" // connects down and left (top right corner)
        case bl = "L" // connects up and right (bottom left corner)
        case br = "J" // connects up and left (bottom right corner)

        /// The base time to print this tile. Obstructions and damaged traces aren't printed.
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

        // MARK: Connections that are certain

        /// `true` if this is a known trace that connects to the tile above.
        var isOpenUp: Bool {
            switch self {
                case .br, .bl, .vertical: true
                default: false
            }
        }

        /// `true` if this is a known trace that connects to the tile below.
        var isOpenDown: Bool {
            switch self {
                case .tl, .tr, .vertical: true
                default: false
            }
        }

        /// `true` if this is a known trace that connects to the tile on the left.
        var isOpenLeft: Bool {
            switch self {
                case .tr, .br, .horizontal: true
                default: false
            }
        }

        /// `true` if this is a known trace that connects to the tile on the right.
        var isOpenRight: Bool {
            switch self {
                case .tl, .bl, .horizontal: true
                default: false
            }
        }

        // MARK: Connections that are certain not to exist

        // These are not simply the opposite of `isOpen…`: a damaged trace might still connect that way,
        // so it is neither open nor known to be closed.

        /// `true` if this tile is an obstruction or a known trace that doesn't connect upwards.
        var isNotOpenUp: Bool {
            switch self {
                case .tl, .tr, .horizontal, .obstruction: true
                default: false
            }
        }

        /// `true` if this tile is an obstruction or a known trace that doesn't connect downwards.
        var isNotOpenDown: Bool {
            switch self {
                case .bl, .br, .horizontal, .obstruction: true
                default: false
            }
        }

        /// `true` if this tile is an obstruction or a known trace that doesn't connect to the left.
        var isNotOpenLeft: Bool {
            switch self {
                case .tl, .bl, .vertical, .obstruction: true
                default: false
            }
        }

        /// `true` if this tile is an obstruction or a known trace that doesn't connect to the right.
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

    /// The number a tile's print time is multiplied by: 1, plus 1 for every tile above it, plus 1000
    /// for every tile to its left.
    func multiplicationFactor(position: Point) -> Int {
        1 + position.y + position.x * 1000
    }

    /// The time to print `tile` at `position`: its base time multiplied by the position factor.
    func cost(for tile: Tile, at position: Point) -> Int {
        tile.microsecondsToPrint * multiplicationFactor(position: position)
    }
}

// MARK: - Parsing
extension Grid where T == Day9.Tile {
    /// Creates a circuit board from lines of text, with one tile per character.
    ///
    /// The width is taken from the first line, so every line should be the same length. Traps if a
    /// character isn't one of `#.|-F7LJ`.
    ///
    /// ```swift
    /// let board = Day9.Circuitboard(["F-7", "|#|", "L-J"])
    /// board[1, 0]   // .horizontal
    /// board[1, 1]   // .obstruction
    /// ```
    init(_ input: [String]) {
        var items = [Day9.Tile]()

        for line in input {
            for character in line {
                guard let tile = Day9.Tile(rawValue: String(character)) else {
                    preconditionFailure("Unknown circuit board tile '\(character)'")
                }
                items.append(tile)
            }
        }

        self.init(columns: input[0].count, items: items)
    }
}
