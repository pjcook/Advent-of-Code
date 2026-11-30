/// Day 7: The Treachery of Whales.
///
/// Each crab submarine has a horizontal position, and all of them must move to the same position
/// using as little fuel as possible. In part 1 each step costs 1 fuel. In part 2 the cost of each
/// step increases by one, so a move of `n` steps costs `1 + 2 + ... + n = n * (n + 1) / 2`.
///
/// Rather than trying every position, each part uses the known best target:
/// - Part 1 minimises the sum of absolute differences, which is minimised at the median.
/// - Part 2 minimises a sum of triangle numbers, whose best position is within half a step of the
///   mean, so only the whole numbers either side of the mean need checking.
///
/// The `b` variants first group the positions into a histogram of position to number of crabs,
/// which makes the fuel calculation cheaper when many crabs share a position.
public struct Day7 {
    public init() {}

    /// Part 1: the fuel needed to align on the median position.
    public func part1(_ input: [Int]) -> Int {
        fuel(to: median(of: input), crabs: input, cost: { $0 })
    }

    /// Part 1 using a histogram of the positions.
    public func part1b(_ input: [Int]) -> Int {
        fuel(to: median(of: input), histogram: histogram(of: input), cost: { $0 })
    }

    /// Part 2: the least fuel over the two whole numbers either side of the mean position.
    public func part2(_ input: [Int]) -> Int {
        meanCandidates(of: input).map { fuel(to: $0, crabs: input, cost: triangle) }.min() ?? 0
    }

    /// Part 2 using a histogram of the positions.
    public func part2b(_ input: [Int]) -> Int {
        let counts = histogram(of: input)
        return meanCandidates(of: input).map { fuel(to: $0, histogram: counts, cost: triangle) }.min() ?? 0
    }

    /// The fuel for a move of `distance` steps when each step costs one more than the last.
    private func triangle(_ distance: Int) -> Int {
        distance * (distance + 1) / 2
    }

    /// The middle position when the crabs are sorted.
    private func median(of positions: [Int]) -> Int {
        positions.sorted()[positions.count / 2]
    }

    /// The whole numbers either side of the mean, one of which is the best target for part 2.
    private func meanCandidates(of positions: [Int]) -> [Int] {
        guard !positions.isEmpty else { return [] }
        let floor = positions.reduce(0, +) / positions.count
        return [floor, floor + 1]
    }

    /// The total fuel for every crab to move to `target`.
    private func fuel(to target: Int, crabs: [Int], cost: (Int) -> Int) -> Int {
        crabs.reduce(0) { $0 + cost(abs($1 - target)) }
    }

    /// The total fuel for every crab to move to `target`, given how many crabs are at each position.
    private func fuel(to target: Int, histogram: [Int: Int], cost: (Int) -> Int) -> Int {
        histogram.reduce(0) { $0 + cost(abs($1.key - target)) * $1.value }
    }

    /// How many crabs are at each position.
    private func histogram(of positions: [Int]) -> [Int: Int] {
        positions.reduce(into: [:]) { $0[$1, default: 0] += 1 }
    }
}
