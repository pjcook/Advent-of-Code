import StandardLibraries

/// Day 3: Perfectly Spherical Houses in a Vacuum.
///
/// Santa delivers presents by moving north, south, east or west (`^ v > <`) from house to house.
/// The puzzle asks how many distinct houses (grid points) receive at least one present.
public struct Day3 {
    public init() {}

    /// Part 1: houses visited by Santa alone.
    ///
    /// Walks the route one step at a time, recording every point in a `Set`. The set discards
    /// repeat visits, so its size is the number of distinct houses. The starting house counts.
    public func part1(_ input: String) -> Int {
        var position = Point.zero
        var visited: Set = [position]

        for case let direction? in input.map(Direction.init(arrow:)) {
            position = position.moved(direction)
            visited.insert(position)
        }

        return visited.count
    }

    /// Part 2: houses visited when Santa and Robo-Santa take turns following the instructions.
    ///
    /// Both start at the same house. Instruction `i` is carried out by Santa when `i` is even and
    /// by Robo-Santa when `i` is odd, so we keep both positions and alternate which one moves.
    public func part2(_ input: String) -> Int {
        var positions = [Point.zero, Point.zero]
        var visited: Set = [Point.zero]
        var mover = 0

        for case let direction? in input.map(Direction.init(arrow:)) {
            positions[mover] = positions[mover].moved(direction)
            visited.insert(positions[mover])
            mover = 1 - mover
        }

        return visited.count
    }
}
