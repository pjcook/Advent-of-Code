import StandardLibraries

/// Day 11: Plutonian Pebbles.
///
/// A row of stones changes every time we blink: a `0` becomes `1`, a stone with an even number of
/// digits splits into two stones (left and right halves), and any other stone is multiplied by
/// 2024. We count the stones after a number of blinks.
///
/// The number of stones grows exponentially, so they are never listed. Every stone evolves
/// independently of its neighbours, so the count a stone produces depends only on its number and
/// how many blinks remain. Those answers repeat constantly (there are only a few thousand
/// distinct numbers), so they are memoised.
public struct Day11 {
    public init() {}

    /// A stone's number together with the blinks still to come; the thing that is memoised.
    struct CacheKey: Hashable {
        let value: Int
        let remaining: Int
    }

    /// The number of stones after `iterations` blinks, for stones given as space-separated numbers.
    public func solve2(_ input: String, iterations: Int) -> Int {
        var cache = [CacheKey: Int]()

        return input.split(whereSeparator: \.isWhitespace)
            .compactMap { Int($0) }
            .reduce(0) { $0 + stoneCount(for: $1, remaining: iterations, cache: &cache) }
    }
}

extension Day11 {
    /// The stones a single stone turns into after one blink.
    func blink(_ stone: Int) -> [Int] {
        if stone == 0 { return [1] }

        let digits = stone.length
        guard digits.isEven else { return [stone * 2024] }

        let divisor = pow(10, digits / 2)
        return [stone / divisor, stone % divisor]
    }

    /// How many stones `stone` becomes after `remaining` more blinks.
    private func stoneCount(for stone: Int, remaining: Int, cache: inout [CacheKey: Int]) -> Int {
        guard remaining > 0 else { return 1 }

        let key = CacheKey(value: stone, remaining: remaining)
        if let result = cache[key] { return result }

        var result = 0
        for next in blink(stone) {
            result += stoneCount(for: next, remaining: remaining - 1, cache: &cache)
        }

        cache[key] = result
        return result
    }
}
