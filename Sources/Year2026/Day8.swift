import StandardLibraries

/// Day 8 of Advent of Code 2026: Word Pass.
///
/// A password is read from a very long string that is grown from a short seed. On each step `N`
/// (starting at 1) the `N` letters starting at the `N`th letter are copied, reversed, onto the end
/// of the string. So step `N` adds `N` letters and the string is `seed.count + N(N+1)/2` letters
/// long afterwards.
///
/// Part 2 asks for letters around position 100,000,000,000,000, which is far too far to build the
/// string. Instead each letter is traced backwards: every letter beyond the seed is a copy of an
/// earlier letter, so following the copies leads to a letter of the seed (see
/// ``generatePassword(seed:start:length:)``).
public struct Day8 {
    /// How far part 2 moves the start of the password along the string.
    private static let part2Offset = 100_000_000_000_000

    public init() {}

    /// Part 1: the password of `length` letters starting at the (1-indexed) position `start`.
    public func part1(seed: String, start: Int, length: Int) -> String {
        generatePassword(seed: Array(seed), start: start, length: length)
    }

    /// Part 2: the same, but with the start position moved along by 100,000,000,000,000.
    public func part2(seed: String, start: Int, length: Int) -> String {
        generatePassword(seed: Array(seed), start: start + Day8.part2Offset, length: length)
    }
}

extension Day8 {
    /// Reads `passwordLength` letters from the extended string, beginning at the 1-indexed
    /// position `start`, without ever building the string.
    func generatePassword(seed: [Character], start: Int, length passwordLength: Int) -> String {
        let base = seed.count

        /// Length of the string after `n` steps.
        func length(afterSteps n: Int) -> Int {
            base + n * (n + 1) / 2
        }

        /// The letter at the 0-indexed position `position`, found by tracing it back to the seed.
        ///
        /// Step `n` copies the letters at positions `n-1 ... 2n-2` in reverse, so the letter at
        /// offset `k` in the block added by step `n` came from position `2n - 2 - k`. That is
        /// always earlier in the string, so repeating this eventually lands inside the seed.
        func character(at position: Int) -> Character {
            var p = position
            while p >= base {
                // Estimate the step `n` whose block contains `p`, then correct any rounding error.
                var n = Int(((Double(8 * (p - base) + 1)).squareRoot() - 1) / 2)
                while length(afterSteps: n) <= p { n += 1 }
                while n > 0 && length(afterSteps: n - 1) > p { n -= 1 }

                let offset = p - length(afterSteps: n - 1)
                p = 2 * n - 2 - offset
            }
            return seed[p]
        }

        // `start` is 1-indexed, the string is 0-indexed.
        return String((start..<start + passwordLength).map { character(at: $0 - 1) })
    }
}
