import StandardLibraries

/// Day 4: Printing Department.
///
/// The grid shows rolls of paper (`@`). A forklift can lift a roll only if fewer than four of its
/// eight neighbours are also rolls. Part 1 counts the rolls that are accessible right now, and
/// part 2 keeps removing accessible rolls (which may free up their neighbours) until none can move.
public struct Day4 {
    public init() {}

    private static let roll = "@"
    private static let empty = "."
    private static let blockedNeighbourCount = 4

    /// Part 1: the number of rolls that can be lifted from the starting layout.
    public func part1(_ input: [String]) -> Int {
        accessibleRolls(in: Grid<String>(input)).count
    }

    /// Part 2: the total number of rolls that can be removed.
    ///
    /// Each round removes every currently accessible roll at once. Removal can only ever make
    /// other rolls more accessible, never less, so repeating until a round removes nothing
    /// removes everything that can possibly be removed, whatever the order.
    public func part2(_ input: [String]) -> Int {
        var grid = Grid<String>(input)
        var removed = 0

        while case let rolls = accessibleRolls(in: grid), !rolls.isEmpty {
            removed += rolls.count
            for point in rolls {
                grid[point] = Self.empty
            }
        }

        return removed
    }

    /// The positions of every roll with fewer than four neighbouring rolls.
    private func accessibleRolls(in grid: Grid<String>) -> [Point] {
        grid.points(for: Self.roll).filter { point in
            let neighbouringRolls = point
                .neighbors(max: grid.bottomRight)
                .count { grid[$0] == Self.roll }
            return neighbouringRolls < Self.blockedNeighbourCount
        }
    }
}
