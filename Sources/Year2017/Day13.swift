/// Day 13: Packet Scanners.
///
/// A packet travels along a firewall one layer per picosecond. Some layers have a scanner that
/// sweeps back and forth over a range of a given length, and the packet is caught if it enters a
/// layer while that layer's scanner is at the top (position 0).
///
/// A scanner of range `n` returns to the top every `2 * (n - 1)` picoseconds, so there is no need
/// to simulate it: a packet reaching layer `depth` at time `delay + depth` is caught exactly when
/// that time is a multiple of the scanner's period.
public struct Day13 {
    public init() {}

    /// Part 1: the severity of a trip that leaves immediately, being the sum of `depth * range`
    /// for every layer in which the packet is caught.
    public func part1(_ input: [String]) -> Int {
        parse(input)
            .filter { $0.catches(delay: 0) }
            .reduce(0) { $0 + $1.depth * $1.range }
    }

    /// Part 2: the shortest delay before leaving that gets the packet through without being caught.
    public func part2(_ input: [String]) -> Int {
        let layers = parse(input)
        return (0...).first { delay in !layers.contains { $0.catches(delay: delay) } } ?? 0
    }

    /// A layer of the firewall that has a scanner.
    struct Layer {
        let depth: Int
        let range: Int

        /// How many picoseconds the scanner takes to get back to the top. A scanner with a range
        /// of 1 never moves, so it is always at the top (a period of 1 matches every time).
        var period: Int { max(1, 2 * (range - 1)) }

        /// Whether a packet that starts after waiting `delay` picoseconds is caught by this layer.
        func catches(delay: Int) -> Bool {
            (delay + depth).isMultiple(of: period)
        }
    }

    /// Reads lines such as `4: 3` (depth: range).
    private func parse(_ input: [String]) -> [Layer] {
        input.compactMap { line in
            let numbers = line.split(whereSeparator: { $0 == ":" || $0 == " " }).compactMap { Int($0) }
            guard numbers.count == 2 else { return nil }
            return Layer(depth: numbers[0], range: numbers[1])
        }
    }
}
