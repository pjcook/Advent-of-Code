/// Day 15: Dueling Generators.
///
/// Two generators each produce a stream of numbers by repeatedly multiplying their previous value
/// by a fixed factor and taking the remainder after dividing by 2147483647. A judge compares the
/// lowest 16 bits of each pair of numbers and counts the matches. Part 1 compares every number,
/// while in part 2 each generator only offers numbers that are multiples of 4 (A) or 8 (B).
public struct Day15 {
    public init() {}

    private static let factorA = 16807
    private static let factorB = 48271
    private static let modulus = 2147483647

    /// Part 1: the number of matches in the first 40 million pairs.
    public func part1(a: Int, b: Int) -> Int {
        judge(a: a, b: b, pairs: 40_000_000, maskA: 0, maskB: 0)
    }

    /// Part 2: the number of matches in the first 5 million pairs, where generator A only offers
    /// multiples of 4 and generator B only multiples of 8.
    public func part2(a: Int, b: Int) -> Int {
        judge(a: a, b: b, pairs: 5_000_000, maskA: 3, maskB: 7)
    }

    /// Counts how many of the next `pairs` offered pairs agree in their lowest 16 bits.
    ///
    /// A value is a multiple of 4 when its lowest two bits are clear, and a multiple of 8 when its
    /// lowest three are clear, so a generator keeps generating until `value & mask == 0`. A mask
    /// of zero accepts every value, which gives the part 1 behaviour.
    private func judge(a: Int, b: Int, pairs: Int, maskA: Int, maskB: Int) -> Int {
        var a = a
        var b = b
        var matches = 0

        for _ in 0..<pairs {
            repeat { a = a * Self.factorA % Self.modulus } while a & maskA != 0
            repeat { b = b * Self.factorB % Self.modulus } while b & maskB != 0

            if a & 0xFFFF == b & 0xFFFF {
                matches += 1
            }
        }

        return matches
    }
}
