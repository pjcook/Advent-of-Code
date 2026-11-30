import StandardLibraries

/// Day 17: Two Steps Forward.
///
/// Rooms form a 4x4 grid and the doors of each room are opened or locked by the MD5 hash of the
/// passcode followed by the path taken so far (`U`, `D`, `L`, `R`). The first four hex digits say
/// whether the up, down, left and right doors are open (`b` to `f`). Because the doors depend on
/// the whole path, the search state is the path itself rather than just the room, and a
/// breadth first search explores paths in order of length.
public struct Day17 {
    public init() {}

    private static let size = 4
    private static let vault = Point(size - 1, size - 1)

    /// Part 1: the shortest path from the top-left room to the vault in the bottom-right.
    ///
    /// Breadth first search reaches the vault by a shortest path first, and trying the doors in
    /// a fixed order makes the result deterministic should several shortest paths exist.
    public func part1(_ input: String) -> String {
        var queue: Queue<Room> = [Room(point: .zero, path: "")]

        while let room = queue.dequeue() {
            if room.point == Day17.vault { return room.path }
            for next in openRooms(from: room, passcode: input) { queue.enqueue(next) }
        }

        return "-1"
    }

    /// Part 2: the length of the longest path that reaches the vault.
    ///
    /// The vault is a dead end (the walk stops on entering it), so every path is finite and the
    /// search is simply exhausted, remembering the longest path that arrived at the vault.
    public func part2(_ input: String) -> Int {
        var queue: Queue<Room> = [Room(point: .zero, path: "")]
        var longest = 0

        while let room = queue.dequeue() {
            if room.point == Day17.vault {
                longest = max(longest, room.path.count)
                continue
            }
            for next in openRooms(from: room, passcode: input) { queue.enqueue(next) }
        }

        return longest
    }

    /// A position in the maze together with the moves made to get there.
    private struct Room {
        let point: Point
        let path: String
    }
}

extension Day17 {
    /// The rooms reachable through the currently unlocked doors, in the order up, down, left, right.
    private func openRooms(from room: Room, passcode: String) -> [Room] {
        let doors = generateMD5Hash(for: passcode + room.path).prefix(4)
        let moves: [(letter: Character, direction: Direction)] = [("U", .up), ("D", .down), ("L", .left), ("R", .right)]
        var rooms = [Room]()

        for (door, move) in zip(doors, moves) where isOpen(door) {
            let next = room.point.moved(move.direction)
            if next.isValid(max: Point(Day17.size, Day17.size)) {
                rooms.append(Room(point: next, path: room.path + String(move.letter)))
            }
        }

        return rooms
    }

    /// Doors are open for the hex digits `b` through `f`.
    func isOpen(_ digit: Character) -> Bool {
        "bcdef".contains(digit)
    }
}
