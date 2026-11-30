import StandardLibraries

/// Day 4: The Ideal Stocking Stuffer.
///
/// Find the lowest positive number that, appended to the puzzle input, gives an MD5 hash
/// starting with a run of zeros (five zeros for part 1, six for part 2).
public struct Day4 {
    public init() {}

    /// Brute-forces the lowest number whose hash of `input + number` starts with `prefix`.
    ///
    /// There is no shortcut with a hash function, so every candidate is tried from zero upwards.
    /// When `prefix` is all zeros (the real puzzles) `md5HasLeadingZeros` is used, which checks the
    /// hash bytes directly and avoids building a hex string for every attempt. Any other prefix
    /// falls back to comparing the full hex digest.
    ///
    /// - Parameters:
    ///   - input: The puzzle's secret key.
    ///   - prefix: The hash prefix to search for. Use `"00000"` for part 1 and `"000000"` for part 2.
    /// - Returns: The lowest matching number, or `nil` if none exists (not reachable in practice).
    public func part1(_ input: String, prefix: String = "00000") -> Int? {
        if prefix.allSatisfy({ $0 == "0" }) {
            return (0...Int.max).first {
                md5HasLeadingZeros(input + String($0), count: prefix.count)
            }
        }

        return (0...Int.max).first {
            generateMD5Hash(for: input + String($0)).hasPrefix(prefix)
        }
    }
}
