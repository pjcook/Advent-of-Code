import StandardLibraries

/// Day 22: Slam Shuffle.
///
/// A deck of space cards is shuffled by a list of techniques: deal into a new stack (reverse),
/// cut N cards, or deal with increment N. Part 1 asks where card 2019 ends up in a deck of 10,007
/// cards. Part 2 uses a deck of 119,315,717,514,047 cards, shuffled 101,741,582,076,661 times,
/// and asks which card is in position 2020.
///
/// Every technique moves a card from position `p` to a new position that is a linear function of
/// `p` modulo the deck size, `a * p + b`:
/// - deal into new stack: `p -> -p - 1`
/// - cut N: `p -> p - N`
/// - deal with increment N: `p -> N * p`
///
/// A linear function of a linear function is still linear, so a whole shuffle collapses to a
/// single `a` and `b`, and repeating it any number of times is a closed-form calculation using
/// modular exponentiation. The deck size in part 2 is prime, which makes division possible by
/// multiplying by a modular inverse.
public struct Day22 {
    public init() {}

    /// One shuffling technique.
    public enum Technique {
        case dealNewStack
        case cut(Int)
        case dealWithIncrement(Int)

        /// Parses a line such as `cut -135` or `deal with increment 7`.
        public init(with string: String) {
            let number = string.split(separator: " ").last.flatMap { Int($0) }
            if string == "deal into new stack" {
                self = .dealNewStack
            } else if string.hasPrefix("cut"), let number {
                self = .cut(number)
            } else if string.hasPrefix("deal with increment"), let number {
                self = .dealWithIncrement(number)
            } else {
                preconditionFailure("Unknown shuffle technique: \(string)")
            }
        }

        /// The linear function `position -> a * position + b` that this technique applies to
        /// the position of a card.
        fileprivate var coefficients: (a: Int, b: Int) {
            switch self {
            case .dealNewStack: (-1, -1)
            case let .cut(count): (1, -count)
            case let .dealWithIncrement(increment): (increment, 0)
            }
        }
    }

    /// Part 1: the position of card 2019 after one shuffle of a 10,007-card deck.
    public func part1(_ input: [String]) -> Int {
        let size = 10_007
        let shuffle = Shuffle(techniques: input.map(Technique.init), size: size)
        return shuffle.position(of: 2019)
    }

    /// Part 2: the card that ends up in position 2020 after a huge number of shuffles.
    ///
    /// If one shuffle sends position `p` to `a * p + b`, then `k` shuffles send it to
    /// `a^k * p + b * (a^k - 1) / (a - 1)`. To find which card finishes in position 2020 we
    /// solve that for `p`.
    public func part2(_ input: [String]) -> Int {
        let size = 119_315_717_514_047
        let repeats = 101_741_582_076_661
        let target = 2020

        let shuffle = Shuffle(techniques: input.map(Technique.init), size: size)
        let aToK = shuffle.power(shuffle.a, repeats)
        let sum = shuffle.multiply(shuffle.b, shuffle.multiply(aToK - 1, shuffle.inverse(shuffle.a - 1)))
        // Solve aToK * p + sum = target for p.
        return shuffle.multiply(target - sum, shuffle.inverse(aToK))
    }
}

/// A whole shuffle expressed as the single linear function `position -> a * position + b`
/// modulo `size`, with the modular arithmetic it needs.
private struct Shuffle {
    let size: Int
    private(set) var a = 1
    private(set) var b = 0

    /// Combines the techniques, in order, into one function.
    ///
    /// Applying `p -> c * p + d` after the current `p -> a * p + b` gives
    /// `p -> c * (a * p + b) + d`.
    init(techniques: [Day22.Technique], size: Int) {
        self.size = size
        for technique in techniques {
            let (c, d) = technique.coefficients
            a = multiply(c, a)
            b = (multiply(c, b) + d).modulo(size)
        }
    }

    /// Where the card starting at `card` is after the shuffle.
    func position(of card: Int) -> Int {
        (multiply(a, card) + b).modulo(size)
    }

    /// `x * y` modulo `size`. The product of two 47-bit numbers overflows 64 bits, so the full
    /// 128-bit product is formed and reduced.
    func multiply(_ x: Int, _ y: Int) -> Int {
        let x = UInt64(x.modulo(size))
        let y = UInt64(y.modulo(size))
        let (high, low) = x.multipliedFullWidth(by: y)
        return Int(UInt64(size).dividingFullWidth((high, low)).remainder)
    }

    /// `base` raised to `exponent`, modulo `size`, by repeated squaring.
    func power(_ base: Int, _ exponent: Int) -> Int {
        var result = 1
        var base = base.modulo(size)
        var exponent = exponent
        while exponent > 0 {
            if exponent & 1 == 1 { result = multiply(result, base) }
            base = multiply(base, base)
            exponent >>= 1
        }
        return result
    }

    /// The multiplicative inverse of `value` modulo `size`, which must be prime (Fermat's little
    /// theorem: `value^(size - 2)` is the inverse).
    func inverse(_ value: Int) -> Int {
        power(value, size - 2)
    }
}

private extension Int {
    /// The remainder after division, always in `0..<modulus` even for negative values.
    func modulo(_ modulus: Int) -> Int {
        let remainder = self % modulus
        return remainder < 0 ? remainder + modulus : remainder
    }
}
