import StandardLibraries

/// Day 20: Infinite Elves and Infinite Houses.
///
/// Elf number `n` visits every `n`th house and leaves presents at each. The puzzle asks for the
/// first house to get a given number of presents. Rather than factorising each house number, the
/// total for every house is built up by letting each elf add its presents in turn (a sieve).
public struct Day20 {
    public init() {}
    
    /// The lowest house number receiving at least `input` presents when each elf delivers
    /// `10 * elf` presents to every multiple of their number.
    public func part1(_ input: Int, start: Int = 1) -> Int {
        lowestHouse(input: input, presentsPerElf: 10, housesPerElf: nil)
    }
    
    /// As part 1, but each elf delivers `11 * elf` presents to only their first 50 houses.
    public func part2(_ input: Int) -> Int {
        lowestHouse(input: input, presentsPerElf: 11, housesPerElf: 50)
    }
    
    /// Sieves the presents delivered to each house. House `input / presentsPerElf + 1` is
    /// always delivered enough by its own elf, so the answer is never beyond that.
    private func lowestHouse(input: Int, presentsPerElf: Int, housesPerElf: Int?) -> Int {
        let limit = input / presentsPerElf + 1
        var presents = [Int](repeating: 0, count: limit + 1)
        for elf in 1...limit {
            let last = housesPerElf.map { min(limit, elf * $0) } ?? limit
            for house in stride(from: elf, through: last, by: elf) {
                presents[house] += elf * presentsPerElf
            }
        }
        return presents.firstIndex { $0 >= input } ?? Int.max
    }
}
