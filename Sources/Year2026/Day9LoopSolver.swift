import StandardLibraries

extension Day9 {
    /// Repairs a circuit board so that every trace joins into a single closed loop.
    ///
    /// Each cell keeps a set of the tiles it could still be (a bit mask, so a set of tiles fits in a `UInt8`).
    /// Two ideas keep the search small:
    ///
    /// 1. **Propagation.** Whenever a cell's options shrink, its neighbours are re-checked using a worklist.
    ///    A neighbour has to open towards this cell exactly when this cell opens towards it, so one decision
    ///    often forces many other tiles, and contradictions are found straight away.
    /// 2. **Early loop detection.** Every edge that is certain to exist is added to a union-find structure.
    ///    Closing a loop is only allowed if that loop contains every trace on the board; any other closed
    ///    loop can never become the single loop, so that branch is abandoned immediately.
    ///
    /// The search never copies the board. Every change is recorded on a trail so a failed guess can be
    /// undone, and the search uses an explicit stack rather than recursion so a large board can't overflow
    /// the call stack.
    struct LoopSolver {
        /// The tile for each bit, in order. Bit 6 is the obstruction.
        private static let tiles: [Tile] = [.vertical, .horizontal, .tl, .tr, .bl, .br, .obstruction]
        private static let obstructionBit: UInt8 = 1 << 6
        private static let allTraces: UInt8 = 0b011_1111

        /// The set of tiles that open in each direction, indexed by direction: up, down, left, right.
        /// Direction `d` faces the opposite direction `d ^ 1`.
        private static let openMasks: [UInt8] = [
            mask(of: \.isOpenUp), mask(of: \.isOpenDown), mask(of: \.isOpenLeft), mask(of: \.isOpenRight)
        ]

        /// The set of tiles for which `isOpen` is true, as a bit mask.
        private static func mask(of isOpen: (Tile) -> Bool) -> UInt8 {
            tiles.enumerated().reduce(0) { isOpen($1.element) ? $0 | (1 << UInt8($1.offset)) : $0 }
        }

        /// The tiles a cell could be when the puzzle gives it as `tile`: any trace if it is damaged,
        /// otherwise just that tile.
        private static func domain(for tile: Tile) -> UInt8 {
            guard tile != .damage else { return allTraces }
            return tiles.firstIndex(of: tile).map { 1 << UInt8($0) } ?? 0
        }

        /// One change made to the solver's state, so that it can be undone.
        private enum Change {
            /// A cell's options were narrowed from `old`.
            case domain(cell: Int, old: UInt8)
            /// A cell's confirmed connections were changed from `old`.
            case confirmed(cell: Int, old: UInt8)
            /// The loop with root `child` was attached under the loop with root `parent`.
            case join(child: Int, parent: Int)
        }

        /// A cell that is being guessed, and the guesses still to try for it.
        private struct Decision {
            /// The length of the trail before the first guess, so the guesses can be undone.
            let trailMark: Int
            let cell: Int
            /// The single-tile masks that the cell could be given.
            let options: [UInt8]
            /// The index in `options` of the guess to try next.
            var nextOption = 0
        }

        private let columns: Int
        /// The index of the neighbour in each direction for every cell (`cell * 4 + direction`), or -1 off the board.
        private let neighbours: [Int]
        /// How many cells are not obstructions: the size of the finished loop.
        private let traceCount: Int

        /// The tiles each cell could still be.
        private var domains: [UInt8]
        /// The directions in which each cell is certain to connect to its neighbour.
        private var confirmed: [UInt8]
        /// Union-find over cells joined by confirmed edges. There's no path compression so it can be undone.
        private var parent: [Int]
        private var size: [Int]

        /// Every change made so far, so that it can be undone when a guess fails.
        private var trail = [Change]()
        /// Cells whose options have changed and whose neighbours still need re-checking.
        private var pending = [Int]()

        /// Prepares to solve `grid`. Nothing is deduced until ``solve()`` is called.
        init(_ grid: Circuitboard) {
            let count = grid.items.count
            let rows = grid.rows
            columns = grid.columns

            var neighbours = [Int](repeating: -1, count: count * 4)
            for cell in 0..<count {
                let x = cell % columns
                let y = cell / columns
                if y > 0 { neighbours[cell * 4] = cell - columns }
                if y < rows - 1 { neighbours[cell * 4 + 1] = cell + columns }
                if x > 0 { neighbours[cell * 4 + 2] = cell - 1 }
                if x < columns - 1 { neighbours[cell * 4 + 3] = cell + 1 }
            }
            self.neighbours = neighbours

            domains = grid.items.map { Self.domain(for: $0) }
            traceCount = domains.count { $0 != Self.obstructionBit }
            confirmed = [UInt8](repeating: 0, count: count)
            parent = Array(0..<count)
            size = [Int](repeating: 1, count: count)
        }

        /// Fills in every damaged trace so the board is one closed loop, or returns `nil` if that is impossible.
        mutating func solve() -> Circuitboard? {
            guard establishInitialState() else { return nil }

            var stack = [Decision]()
            while true {
                if let cell = nextUndecidedCell(from: stack.last?.cell ?? 0) {
                    let domain = domains[cell]
                    let options = (0..<UInt8(Self.tiles.count)).map { (1 as UInt8) << $0 }.filter { domain & $0 != 0 }
                    stack.append(Decision(trailMark: trail.count, cell: cell, options: options))
                } else if isSingleLoop {
                    return makeGrid()
                }

                // Either a new decision was just pushed, or the board is full but not a single loop.
                // Both mean "try the next option of the latest decision".
                guard advance(&stack) else { return nil }
            }
        }
    }
}

// MARK: - Search
extension Day9.LoopSolver {
    /// Tries the next option of the latest decision, undoing it and moving back to earlier decisions as
    /// options run out. Returns `false` when every possibility has been tried.
    private mutating func advance(_ stack: inout [Decision]) -> Bool {
        while var decision = stack.popLast() {
            undo(to: decision.trailMark)
            guard decision.nextOption < decision.options.count else { continue }

            let option = decision.options[decision.nextOption]
            decision.nextOption += 1
            stack.append(decision)

            if restrict(decision.cell, to: option) && propagate() {
                return true
            }
            pending.removeAll()
        }
        return false
    }

    /// The next cell with more than one option, starting the search at `start` because every earlier cell is
    /// already decided. Prefers a cell with only two options, looking no further than one row's worth of cells.
    private func nextUndecidedCell(from start: Int) -> Int? {
        var best: Int?
        var bestCount = Int.max
        var examined = 0

        for cell in start..<domains.count {
            let count = domains[cell].nonzeroBitCount
            guard count > 1 else { continue }
            if count < bestCount {
                best = cell
                bestCount = count
            }
            examined += 1
            if count == 2 || examined >= columns { break }
        }
        return best
    }

    /// Whether every trace on the board belongs to the same loop.
    private var isSingleLoop: Bool {
        guard let first = domains.firstIndex(where: { $0 != Self.obstructionBit }) else { return false }
        return size[root(of: first)] == traceCount
    }

    /// The finished board. Every cell must have been reduced to a single tile.
    private func makeGrid() -> Day9.Circuitboard {
        Day9.Circuitboard(columns: columns, items: domains.map { Self.tiles[$0.trailingZeroBitCount] })
    }
}

// MARK: - Propagation
extension Day9.LoopSolver {
    /// Applies the fixed tiles, the board edges and the given tiles' connections before any guessing.
    fileprivate mutating func establishInitialState() -> Bool {
        // Nothing can open off the edge of the board.
        for cell in domains.indices {
            for direction in 0..<4 where neighbours[cell * 4 + direction] < 0 {
                guard restrict(cell, to: ~Self.openMasks[direction]) else { return false }
            }
        }
        for cell in domains.indices {
            guard confirmEdges(at: cell) else { return false }
        }

        pending = Array(domains.indices)
        return propagate()
    }

    /// Removes options from a cell. Returns `false` if that leaves it with none, or closes a loop too early.
    private mutating func restrict(_ cell: Int, to mask: UInt8) -> Bool {
        let old = domains[cell]
        let new = old & mask
        guard new != old else { return true }
        guard new != 0 else { return false }

        trail.append(.domain(cell: cell, old: old))
        domains[cell] = new
        pending.append(cell)
        return confirmEdges(at: cell)
    }

    /// Re-checks the neighbours of every changed cell until nothing changes. Returns `false` on a contradiction.
    private mutating func propagate() -> Bool {
        while let cell = pending.popLast() {
            let domain = domains[cell]

            for direction in 0..<4 {
                let neighbour = neighbours[cell * 4 + direction]
                guard neighbour >= 0 else { continue }

                // The neighbour opens towards this cell exactly when this cell opens towards the neighbour.
                let facing = Self.openMasks[direction ^ 1]
                var mask = UInt8.max
                if domain & Self.openMasks[direction] == 0 { mask &= ~facing }
                if domain & ~Self.openMasks[direction] == 0 { mask &= facing }

                guard restrict(neighbour, to: mask) else {
                    pending.removeAll()
                    return false
                }
            }
        }
        return true
    }

    /// Records every connection that this cell is now certain to make, joining the loops they belong to.
    ///
    /// Returns `false` if a connection would close a loop that doesn't contain every trace.
    private mutating func confirmEdges(at cell: Int) -> Bool {
        let domain = domains[cell]

        for direction in 0..<4 {
            let bit = UInt8(1) << UInt8(direction)
            guard domain & ~Self.openMasks[direction] == 0, confirmed[cell] & bit == 0 else { continue }

            let neighbour = neighbours[cell * 4 + direction]
            guard neighbour >= 0 else { return false }

            setConfirmed(confirmed[cell] | bit, at: cell)
            setConfirmed(confirmed[neighbour] | (UInt8(1) << UInt8(direction ^ 1)), at: neighbour)

            let first = root(of: cell)
            let second = root(of: neighbour)
            if first == second {
                // Closing a loop is only fine if it is the finished one.
                guard size[first] == traceCount else { return false }
            } else {
                let (child, newParent) = size[first] < size[second] ? (first, second) : (second, first)
                parent[child] = newParent
                size[newParent] += size[child]
                trail.append(.join(child: child, parent: newParent))
            }
        }
        return true
    }

    /// Sets the confirmed connections of a cell, recording the old value on the trail.
    private mutating func setConfirmed(_ value: UInt8, at cell: Int) {
        trail.append(.confirmed(cell: cell, old: confirmed[cell]))
        confirmed[cell] = value
    }

    /// The representative cell of the loop that `cell` belongs to.
    private func root(of cell: Int) -> Int {
        var current = cell
        while parent[current] != current {
            current = parent[current]
        }
        return current
    }

    /// Reverses every change made after the trail was `mark` entries long.
    private mutating func undo(to mark: Int) {
        while trail.count > mark {
            switch trail.removeLast() {
                case .domain(let cell, let old):
                    domains[cell] = old
                case .confirmed(let cell, let old):
                    confirmed[cell] = old
                case .join(let child, let newParent):
                    parent[child] = child
                    size[newParent] -= size[child]
            }
        }
        pending.removeAll()
    }
}
