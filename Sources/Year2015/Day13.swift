import StandardLibraries

/// Day 13: Knights of the Dinner Table.
///
/// Guests sit around a circular table, and each has a happiness change for sitting next to each
/// neighbour. The goal is the seating order with the greatest total happiness. With only a few
/// guests every seating order can be tried.
public struct Day13 {
    public init() {}

    /// Happiness each guest gains (or loses) from sitting beside another, keyed by `"A -> B"`.
    private typealias Happiness = [String: Int]

    private static let regex = try! RegularExpression(
        pattern: #"^(\w+) would (lose|gain) (\d+) happiness units by sitting next to (\w+)\.$"#
    )

    /// Part 1: the greatest total happiness change of any seating arrangement.
    public func part1(_ input: [String]) throws -> Int {
        let (guests, happiness) = try parse(input)
        return bestArrangement(of: guests, happiness: happiness)
    }

    /// Part 2: the same, after adding yourself to the table.
    ///
    /// You have a happiness change of zero with everyone, so no extra data is needed: a missing
    /// pair in the lookup counts as zero.
    public func part2(_ input: [String]) throws -> Int {
        let (guests, happiness) = try parse(input)
        return bestArrangement(of: guests + ["Me"], happiness: happiness)
    }

    /// Tries every seating order and returns the highest total.
    ///
    /// The table is circular, so the last guest is also next to the first. A pair's value counts
    /// both directions, because each person has their own feelings about the other.
    private func bestArrangement(of guests: [String], happiness: Happiness) -> Int {
        var best = Int.min

        guests.forEachOrdering { seating in
            let neighbours = zip(seating, seating.dropFirst() + seating.prefix(1))
            let total = neighbours.reduce(0) { total, pair in
                total + happiness[key(pair.0, pair.1), default: 0] + happiness[key(pair.1, pair.0), default: 0]
            }
            best = max(best, total)
        }

        return best
    }

    /// Reads lines such as `Alice would gain 54 happiness units by sitting next to Bob.`.
    private func parse(_ input: [String]) throws -> ([String], Happiness) {
        var guests = Set<String>()
        var happiness = Happiness()

        for line in input where !line.isEmpty {
            let match = try Self.regex.match(line)
            let source = try match.string(at: 0)
            let amount = try match.integer(at: 2)
            let neighbour = try match.string(at: 3)

            guests.insert(source)
            happiness[key(source, neighbour)] = try match.string(at: 1) == "gain" ? amount : -amount
        }

        return (guests.sorted(), happiness)
    }

    private func key(_ source: String, _ destination: String) -> String {
        "\(source) -> \(destination)"
    }
}
