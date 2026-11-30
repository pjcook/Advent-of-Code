import StandardLibraries

/// Day 8: Resonant Collinearity.
///
/// Antennas with the same frequency (character) create antinodes along the line through each pair
/// of them. In part 1 an antinode appears on each side of the pair, as far beyond one antenna as
/// the two are apart. In part 2 antinodes appear at every multiple of that spacing, including on
/// the antennas themselves. The answer is the number of distinct antinode cells inside the map.
public struct Day8 {
    public init() {}

    /// Part 1: the number of unique antinode locations, one step beyond each antenna of every pair.
    public func part1(_ input: [String]) -> Int {
        antinodes(in: input, repeating: false)
    }

    /// Part 2: the number of unique antinode locations along the whole line through every pair.
    public func part2(_ input: [String]) -> Int {
        antinodes(in: input, repeating: true)
    }

    public struct Node: Hashable {
        public let point: Point
        public let char: String
    }

    /// Finds the distinct antinodes inside the map.
    ///
    /// For each pair of same-frequency antennas `p1` and `p2`, let `d = p1 - p2`. Stepping from
    /// `p1` by `+d` and from `p2` by `-d` walks away from the pair along their line. With
    /// `repeating` the walk continues to the edge of the map and the antennas themselves count.
    private func antinodes(in input: [String], repeating: Bool) -> Int {
        let grid = Grid<String>(input)
        let limit = grid.bottomRight
        var results = Set<Point>()

        for (_, nodes) in antennas(in: grid) {
            for (index, first) in nodes.enumerated() {
                for second in nodes[(index + 1)...] {
                    let p1 = first.point
                    let p2 = second.point
                    let delta = p1 - p2

                    if repeating {
                        results.insert(p1)
                        results.insert(p2)
                    }

                    var beyondFirst = p1 + delta
                    while beyondFirst.isValid(max: limit) {
                        results.insert(beyondFirst)
                        guard repeating else { break }
                        beyondFirst = beyondFirst + delta
                    }

                    var beyondSecond = p2 - delta
                    while beyondSecond.isValid(max: limit) {
                        results.insert(beyondSecond)
                        guard repeating else { break }
                        beyondSecond = beyondSecond - delta
                    }
                }
            }
        }

        return results.count
    }

    /// The antennas in the grid, grouped by frequency.
    private func antennas(in grid: Grid<String>) -> [String: [Node]] {
        var antennas = [String: [Node]]()

        for (index, char) in grid.items.enumerated() where char != "." {
            antennas[char, default: []].append(Node(point: grid.point(for: index), char: char))
        }

        return antennas
    }
}
