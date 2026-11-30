import StandardLibraries

/// Day 16: Aunt Sue.
///
/// Of 500 Aunts called Sue, exactly one sent the gift. Each Sue remembers a few facts about
/// herself, and a "ticker tape" machine reports the compounds found in the gift. The answer is
/// the number of the Sue whose remembered facts all fit the machine's readings.
public struct Day16 {
    public init() {}

    /// The machine's readings, as used for part 2.
    private static let tickerTape = [
        "children": 3, "cats": 7, "samoyeds": 2, "pomeranians": 3, "akitas": 0,
        "vizslas": 0, "goldfish": 5, "trees": 3, "cars": 2, "perfumes": 1,
    ]

    /// Part 1: the number of the Sue whose facts all exactly match the readings in `tickerTape`.
    ///
    /// Returns `-1` if no Sue matches.
    public func part1(_ input: [String], tickerTape: [String: Int]) throws -> Int {
        try findSue(in: input) { compound, remembered in
            tickerTape[compound] == remembered
        }
    }

    /// Part 2: the same search, but the machine's readings are ranges rather than exact values.
    ///
    /// The retroencabulator's output means a Sue's `cats` and `trees` must be *greater than* the
    /// reading, `pomeranians` and `goldfish` must be *fewer than* it, and every other compound
    /// must match exactly.
    public func part2(_ input: [String]) throws -> Int {
        try findSue(in: input) { compound, remembered in
            guard let reading = Self.tickerTape[compound] else { return false }
            switch compound {
            case "cats", "trees": return remembered > reading
            case "pomeranians", "goldfish": return remembered < reading
            default: return remembered == reading
            }
        }
    }

    /// The 1-based number of the first Sue for whom `matches` is true for every remembered fact.
    ///
    /// Compounds a Sue doesn't remember are never tested, so they can't rule her out.
    private func findSue(in input: [String], matches: (_ compound: String, _ remembered: Int) -> Bool) throws -> Int {
        let sues = try parse(input)
        let index = sues.firstIndex { facts in
            facts.allSatisfy { matches($0.key, $0.value) }
        }
        return index.map { $0 + 1 } ?? -1
    }

    /// Reads lines such as `Sue 1: cars: 9, akitas: 3, goldfish: 0` into a dictionary of facts per Sue.
    public func parse(_ input: [String]) throws -> [[String: Int]] {
        let regex = try RegularExpression(pattern: #"^\w+ \d+: (\w+): (\d+), (\w+): (\d+), (\w+): (\d+)$"#)

        return try input.filter { !$0.isEmpty }.map { line in
            let match = try regex.match(line)
            return [
                try match.string(at: 0): try match.integer(at: 1),
                try match.string(at: 2): try match.integer(at: 3),
                try match.string(at: 4): try match.integer(at: 5),
            ]
        }
    }
}
