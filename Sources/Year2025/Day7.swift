import StandardLibraries

/// Day 7: Laboratories.
///
/// A tachyon beam enters the manifold at `S` and travels downwards. Whenever it reaches a
/// splitter (`^`) the beam stops and two new beams continue from the cells either side of it.
/// Part 1 counts the splitters that get hit, and part 2 counts the timelines of a single particle
/// that takes one of the two paths at every splitter.
///
/// Both answers come from walking down the grid one row at a time while tracking, for each column
/// that currently holds a beam, how many timelines have arrived there.
public struct Day7 {
    public init() {}

    private static let start: Character = "S"
    private static let splitter: Character = "^"

    /// Part 1: how many splitters the beam hits.
    public func part1(_ input: [String]) -> Int {
        simulate(input).splittersHit
    }

    /// Part 2: how many different timelines the particle can end up in.
    public func part2(_ input: [String]) -> Int {
        simulate(input).timelines
    }

    /// Sends the beam through the manifold and returns the splitters hit and the timeline count.
    ///
    /// `beams` maps a column to how many timelines currently have a beam in it. Beams merging in
    /// one column share a future, so they are just added together. At a splitter each timeline
    /// forks, adding one to the total (starting from one timeline) and sending the count to both
    /// neighbouring columns. Beams that leave the sides of the grid are dropped. This is much
    /// cheaper than following every path, as the number of timelines grows exponentially.
    private func simulate(_ input: [String]) -> (splittersHit: Int, timelines: Int) {
        let rows = input.map(Array.init)
        guard let startRow = rows.firstIndex(where: { $0.contains(Self.start) }),
              let startColumn = rows[startRow].firstIndex(of: Self.start) else {
            return (0, 0)
        }

        var beams = [startColumn: 1]
        var splittersHit = 0
        var timelines = 1

        for row in rows[(startRow + 1)...] {
            var next: [Int: Int] = [:]

            for (column, count) in beams {
                if row[column] == Self.splitter {
                    splittersHit += 1
                    timelines += count

                    if column > 0 {
                        next[column - 1, default: 0] += count
                    }
                    if column + 1 < row.count {
                        next[column + 1, default: 0] += count
                    }
                } else {
                    next[column, default: 0] += count
                }
            }

            beams = next
        }

        return (splittersHit, timelines)
    }
}
