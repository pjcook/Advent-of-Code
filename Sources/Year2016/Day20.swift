/// Day 20: Firewall Rules.
///
/// The input is a blacklist of IP address ranges, which overlap freely, over the range
/// 0...4294967295. Sorting the ranges by their start lets a single sweep find the gaps between
/// them, which are the allowed addresses.
public struct Day20 {
    public init() {}

    private static let maximumAddress = 4_294_967_295

    /// Part 1: the lowest allowed address.
    ///
    /// `value` is the lowest address not yet ruled out. A range starting at or below it pushes it
    /// past the end of that range; the first range starting beyond it leaves it free.
    public func part1(_ input: [String]) -> Int {
        var value = 0

        for range in parse(input).sorted(by: { $0.lowerBound < $1.lowerBound }) {
            if range.lowerBound > value { break }
            value = max(value, range.upperBound + 1)
        }

        return value
    }

    /// Part 2: how many addresses are allowed.
    ///
    /// During the same sweep, the addresses between the end of everything blocked so far and the
    /// start of the next range are allowed; after the last range, the rest up to the maximum is too.
    public func part2(_ input: [String]) -> Int {
        var allowed = 0
        var nextFree = 0

        for range in parse(input).sorted(by: { $0.lowerBound < $1.lowerBound }) {
            if range.lowerBound > nextFree { allowed += range.lowerBound - nextFree }
            nextFree = max(nextFree, range.upperBound + 1)
        }

        return allowed + max(0, Day20.maximumAddress + 1 - nextFree)
    }
}

extension Day20 {
    /// Reads lines such as `5-8` into closed ranges.
    func parse(_ input: [String]) -> [ClosedRange<Int>] {
        input.compactMap { line in
            let values = line.split(separator: "-").compactMap { Int($0) }
            guard values.count == 2, values[0] <= values[1] else { return nil }
            return values[0]...values[1]
        }
    }
}
