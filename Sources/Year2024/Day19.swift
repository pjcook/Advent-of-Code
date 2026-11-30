import StandardLibraries

/// Day 19: Linen Layout.
///
/// A towel pattern is a string of coloured stripes that must be built by laying together smaller
/// towel designs. The first line lists the available designs and the rest are the patterns to
/// make. Part 1 counts the patterns that can be made at all; part 2 sums the number of different
/// ways each can be made.
///
/// The number of ways to build a pattern is the sum, over every design that starts it, of the ways
/// to build the rest. The same remaining suffixes come up again and again, so each suffix's count is
/// memoised, which turns an exponential search into a quick one. Part 1 is then simply "is the
/// count above zero".
public struct Day19 {
    public init() {}

    typealias Pattern = String
    typealias Sequence = String

    /// Part 1: the number of patterns that can be made.
    public func part1(_ input: [String]) -> Int {
        let (designs, patterns) = parse(input)
        var cache = [Substring: Int]()
        return patterns.count { ways(to: Substring($0), using: designs, cache: &cache) > 0 }
    }

    /// Part 2: the total number of ways of making all the patterns.
    public func part2(_ input: [String]) -> Int {
        let (designs, patterns) = parse(input)
        var cache = [Substring: Int]()
        return patterns.reduce(0) { $0 + ways(to: Substring($1), using: designs, cache: &cache) }
    }
}

extension Day19 {
    /// Reads the available designs (first line) and the patterns wanted (after a blank line).
    func parse(_ input: [String]) -> ([Pattern], [Sequence]) {
        guard let first = input.first else { return ([], []) }
        let designs = first.split(separator: ", ").map(String.init)
        let patterns = input.dropFirst().filter { !$0.isEmpty }
        return (designs, Array(patterns))
    }

    /// The number of ways `remaining` can be built from the designs.
    ///
    /// An empty remainder has exactly one way: lay nothing further.
    private func ways(to remaining: Substring, using designs: [Pattern], cache: inout [Substring: Int]) -> Int {
        if remaining.isEmpty { return 1 }
        if let result = cache[remaining] { return result }

        var count = 0
        for design in designs where remaining.hasPrefix(design) {
            count += ways(to: remaining.dropFirst(design.count), using: designs, cache: &cache)
        }

        cache[remaining] = count
        return count
    }
}
