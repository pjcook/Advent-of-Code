import StandardLibraries

/// Day 12 of Advent of Code 2026: Unfathomable Workshop.
///
/// The input describes types of room, each with a "recursive" grid (a square of room names) and a
/// "mundane" grid (a square of walls and floor with a doorway in the middle of each side). The
/// workshop is room `T` deployed in recursive mode and expanded eight times, with every room on the
/// resulting map then deployed in mundane mode. That map is nearly ten million cells across, so it
/// is never built; see ``Workshop`` for how routes across it are measured.
///
/// Only part 1 is available: the fewest steps from the left side of the map to the right.
public struct Day12 {
    public init() {}

    /// Part 1: the fewest steps from any empty space in the leftmost column of the fully expanded
    /// workshop to any empty space in the rightmost column.
    ///
    /// Returns `-1` if the input has no room `T` or there is no route across.
    public func part1(_ input: [String]) -> Int {
        let workshop = Workshop(rooms: parse(input))
        return workshop.shortestRoute(rootID: "T", expansions: 8) ?? -1
    }
}

extension Day12 {
    /// Parses the puzzle input into rooms keyed by their (case sensitive) ID.
    ///
    /// Each room is a header line such as `Room "r":`, followed by a "recursive" grid and then a
    /// "mundane" grid. Blank lines separate the blocks, so the input is split into non-empty
    /// blocks which are consumed in groups of three: header, recursive grid, mundane grid.
    func parse(_ input: [String]) -> [Character: Room] {
        // Split into blocks of consecutive non-empty lines, dropping the blank separators.
        let blocks = input
            .split(separator: "", omittingEmptySubsequences: true)
            .map { Array($0) }

        var rooms = [Character: Room]()

        for start in stride(from: 0, to: blocks.count - 2, by: 3) {
            // The header is `Room "r":`, so the ID is the character between the quotes.
            let header = blocks[start][0]
            guard let id = header.split(separator: "\"").dropFirst().first?.first else { continue }

            rooms[id] = Room(
                id: id,
                recursiveGrid: Grid<String>(blocks[start + 1]),
                mundaneGrid: Grid<String>(blocks[start + 2])
            )
        }

        return rooms
    }
}
