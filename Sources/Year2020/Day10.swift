/// Day 10: Adapter Array.
///
/// Joltage adapters can be chained when each is 1 to 3 jolts above the previous one. The charging
/// outlet is 0 jolts and the device is always 3 jolts above the highest adapter. The tests pass
/// the adapter ratings already sorted in ascending order.
///
/// Part 1 multiplies the number of 1-jolt gaps by the number of 3-jolt gaps in the single chain
/// that uses every adapter. Part 2 counts every valid arrangement of adapters.
public struct Day10 {
    public init() {}

    /// Part 1: (number of 1-jolt differences) * (number of 3-jolt differences).
    ///
    /// Using every adapter in sorted order, the gaps between neighbours are the differences.
    /// `count3` starts at 1 for the final step to the device, which is always 3 jolts.
    public func part1(_ input: [Int]) -> Int {
        var count1 = 0, count3 = 1, previous = 0
        for value in input {
            switch abs(previous - value) {
            case 1: count1 += 1
            case 3: count3 += 1
            default: break
            }
            previous = value
        }
        return count1 * count3
    }

    /// Part 2: the number of distinct valid adapter chains from the outlet to the device.
    ///
    /// Dynamic programming over the sorted ratings: the number of ways to reach an adapter is the
    /// sum of the ways to reach each earlier adapter within 3 jolts below it (at most the three
    /// preceding entries). The outlet counts as one way; ratings not yet seen default to 1, which is
    /// only ever used for the outlet because every other rating is stored once computed. The final
    /// adapter's count equals the total, as the device adds no choice.
    public func part2(_ input: [Int]) -> Int {
        let ratings = [0] + input
        var ways = [Int: Int]()

        for index in ratings.indices {
            let value = ratings[index]
            let candidates = ratings[max(index - 3, 0)..<index].filter { $0 >= value - 3 }
            let count = candidates.reduce(0) { $0 + ways[$1, default: 1] }
            if value > 0 {
                ways[value] = count
            }
        }

        return ratings.last.flatMap { ways[$0] } ?? 1
    }
}
