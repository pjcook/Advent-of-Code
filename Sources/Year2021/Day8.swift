import StandardLibraries

/// Day 8: Seven Segment Search.
///
/// Each line of input shows the ten unique signal patterns of a four digit seven-segment display
/// whose wires have been scrambled, a `|`, then the four patterns that make up the displayed
/// number. Part 1 counts the output digits that can be recognised by their length alone. Part 2
/// decodes every display and adds up the numbers.
///
/// Digits 1, 4, 7 and 8 use a unique number of segments (2, 4, 3 and 7). The rest are found by
/// relating them to those, and there are two ways of doing it:
/// - `part2` works out which wire drives each of the seven segments, then translates the output.
/// - `part2b` works out which pattern is each digit directly using subset/superset tests.
///
/// ```
///   aaaa
///  b    c
///  b    c
///   dddd
///  e    f
///  e    f
///   gggg
/// ```
public struct Day8 {
    public init() {}

    /// One row per line of input. Columns 0-9 are the ten signal patterns, and columns 10-13 are
    /// the four output patterns. Each pattern is the set of wires that are lit.
    public typealias Patterns = Grid<Set<Character>>

    private static let columnsPerLine = 14
    private static let outputColumns = 10..<14

    /// The segments lit for each digit 0-9, in the unscrambled display.
    private static let digitSegments = [
        "abcefg", "cf", "acdeg", "acdfg", "bcdf", "abdfg", "abdefg", "acf", "abcdefg", "abcdfg"
    ]

    /// Part 1: how many output digits are a 1, 4, 7 or 8, which are the only digits to use 2, 4,
    /// 3 and 7 segments respectively.
    public func part1(_ input: [String]) throws -> Int {
        let grid = try parse(input)
        let uniqueLengths = [2, 4, 3, 7]
        return (0..<grid.rows).reduce(0) { total, y in
            total + Self.outputColumns.count { uniqueLengths.contains(grid[$0, y].count) }
        }
    }

    /// Part 2: the sum of the output numbers, decoding each line by working out the wiring.
    ///
    /// The wire behind each segment is deduced from how often it appears in groups of digits:
    /// - `a` is the wire in 7 (`acf`) that is not in 1 (`cf`).
    /// - Of the five-segment digits (2, 3, 5), `a`, `d` and `g` are in all three and `b` and `e`
    ///   in only one. So the wires in all three, less those of 7, are `d` and `g`; `g` is the one
    ///   not in 4 and `d` the one that is.
    /// - `b` is what is left of 4 after removing 1 and `d`, which leaves `e` as the other wire
    ///   seen only once.
    /// - Of the six-segment digits (0, 6, 9), `c`, `d` and `e` are in two of the three, so `c`
    ///   is what is left after removing `d` and `e`, and `f` is the other wire of 1.
    public func part2(_ input: [String]) throws -> Int {
        let grid = try parse(input)
        return try (0..<grid.rows).reduce(0) { total, y in
            let wires = try wiring(of: grid, line: y)
            // Translate each digit's segments into the scrambled wires that light it.
            let digitForPattern = Dictionary(uniqueKeysWithValues: Self.digitSegments.enumerated().map { digit, segments in
                (Set(segments.compactMap { wires[$0] }), digit)
            })
            return try total + number(from: grid, line: y, digitForPattern: digitForPattern)
        }
    }

    /// Part 2 again, but identifying each pattern as a digit directly.
    ///
    /// With 1, 4, 7 and 8 known by length, the others follow from which of them each pattern
    /// contains. Among the six-segment patterns, only 9 contains all of 4, and of the rest only 0
    /// contains all of 1, leaving 6. Among the five-segment patterns, only 3 contains all of 1,
    /// and of the rest only 5 fits inside 9, leaving 2.
    public func part2b(_ input: [String]) throws -> Int {
        let grid = try parse(input)
        return try (0..<grid.rows).reduce(0) { total, y in
            let digitForPattern = try digits(of: grid, line: y)
            return try total + number(from: grid, line: y, digitForPattern: digitForPattern)
        }
    }

    /// The four digit number shown by the output patterns of a line.
    private func number(
        from grid: Patterns,
        line y: Int,
        digitForPattern: [Set<Character>: Int]
    ) throws -> Int {
        try Self.outputColumns.reduce(0) { number, x in
            guard let digit = digitForPattern[grid[x, y]] else {
                throw RegularExpression.NoMatch(input: "Unknown pattern on line \(y + 1)")
            }
            return number * 10 + digit
        }
    }

    /// The signal patterns on a line, grouped by how many segments they light.
    private func patternsByLength(of grid: Patterns, line y: Int) -> [Int: Set<Set<Character>>] {
        var groups = [Int: Set<Set<Character>>]()
        for x in 0..<10 {
            groups[grid[x, y].count, default: []].insert(grid[x, y])
        }
        return groups
    }

    /// Identifies which pattern on a line is each digit, using subset and superset tests.
    private func digits(of grid: Patterns, line y: Int) throws -> [Set<Character>: Int] {
        let groups = patternsByLength(of: grid, line: y)
        guard
            let one = groups[2]?.first,
            let four = groups[4]?.first,
            let seven = groups[3]?.first,
            let eight = groups[7]?.first,
            var sixes = groups[6],
            var fives = groups[5],
            let nine = sixes.first(where: { $0.isSuperset(of: four) })
        else {
            throw RegularExpression.NoMatch(input: "Unsolvable line \(y + 1)")
        }
        sixes.remove(nine)

        guard
            let zero = sixes.first(where: { $0.isSuperset(of: one) }),
            let three = fives.first(where: { $0.isSuperset(of: one) })
        else {
            throw RegularExpression.NoMatch(input: "Unsolvable line \(y + 1)")
        }
        sixes.remove(zero)
        fives.remove(three)

        guard
            let six = sixes.first,
            let five = fives.first(where: { $0.isSubset(of: nine) })
        else {
            throw RegularExpression.NoMatch(input: "Unsolvable line \(y + 1)")
        }
        fives.remove(five)

        guard let two = fives.first else {
            throw RegularExpression.NoMatch(input: "Unsolvable line \(y + 1)")
        }

        return [zero: 0, one: 1, two: 2, three: 3, four: 4, five: 5, six: 6, seven: 7, eight: 8, nine: 9]
    }

    /// Works out which scrambled wire drives each real segment (`a`-`g`) on a line.
    /// See `part2` for the reasoning.
    private func wiring(of grid: Patterns, line y: Int) throws -> [Character: Character] {
        let groups = patternsByLength(of: grid, line: y)
        guard
            let one = groups[2]?.first,
            let four = groups[4]?.first,
            let seven = groups[3]?.first,
            let fives = groups[5],
            let sixes = groups[6]
        else {
            throw RegularExpression.NoMatch(input: "Unsolvable line \(y + 1)")
        }

        let fiveCounts = wireCounts(fives)
        let sixCounts = wireCounts(sixes)

        let inAllFives = Set(fiveCounts.filter { $0.value == 3 }.keys)
        let inOneFive = Set(fiveCounts.filter { $0.value == 1 }.keys)
        let inTwoSixes = Set(sixCounts.filter { $0.value == 2 }.keys)

        guard
            let a = seven.subtracting(one).first,
            let g = inAllFives.subtracting(seven).subtracting(four).first,
            let d = inAllFives.subtracting(seven).subtracting([g]).first,
            let b = four.subtracting(one).subtracting([d]).first,
            let e = inOneFive.subtracting([b]).first,
            let c = inTwoSixes.subtracting([d, e]).first,
            let f = one.subtracting([c]).first
        else {
            throw RegularExpression.NoMatch(input: "Unsolvable line \(y + 1)")
        }

        return ["a": a, "b": b, "c": c, "d": d, "e": e, "f": f, "g": g]
    }

    /// How many of the patterns each wire appears in.
    private func wireCounts(_ patterns: Set<Set<Character>>) -> [Character: Int] {
        var counts = [Character: Int]()
        for pattern in patterns {
            for wire in pattern {
                counts[wire, default: 0] += 1
            }
        }
        return counts
    }

    /// Matches ten signal patterns, a `|` separator, then four output patterns.
    private static let regex: RegularExpression = {
        let patterns: [String] = Array(repeating: "([a-g]+)", count: 10)
        let outputs: [String] = Array(repeating: "([a-g]+)", count: 4)
        let pattern = "^" + patterns.joined(separator: " ") + " \\| " + outputs.joined(separator: " ") + "$"
        return try! RegularExpression(.init(pattern))
    }()

    /// Parses each line into 14 patterns, which become one row of the grid.
    public func parse(_ input: [String]) throws -> Patterns {
        var items = [Set<Character>]()

        for line in input {
            let match = try Self.regex.match(line)
            for i in 0..<Self.columnsPerLine {
                items.append(Set(try match.string(at: i)))
            }
        }

        return Patterns(columns: Self.columnsPerLine, items: items)
    }
}
