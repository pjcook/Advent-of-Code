import StandardLibraries

/// Day 8 of Advent of Code 2026.
///
/// Awaiting a solution: this is a placeholder template and both parts currently return `0`.
public struct Day8 {
    public init() {}

    /// Part 1: not yet solved.
    public func part1(seed: String, start: Int, length: Int) -> String {
        generatePassword(seed: Array(seed), start: start, length: length)
    }

    /// Part 2: not yet solved.
    public func part2(seed: String, start: Int, length: Int) -> String {
        generatePassword(seed: Array(seed), start: start+100000000000000, length: length)
    }
}

extension Day8 {
    func generatePassword(seed: [Character], start: Int, length passwordLength: Int) -> String {
        let base = seed.count

        /// Length of the string after `n` steps.
        func length(afterSteps n: Int) -> Int {
            base + n * (n + 1) / 2
        }

        /// Character at 0-indexed position `p`, found by tracing it back to the start string.
        func character(at position: Int) -> Character {
            var p = position
            while p >= base {
                // Estimate the step n whose added block contains p, then correct the estimate.
                var n = Int(((Double(8 * (p - base) + 1)).squareRoot() - 1) / 2)
                while length(afterSteps: n) <= p { n += 1 }
                while n > 0 && length(afterSteps: n - 1) > p { n -= 1 }

                let k = p - length(afterSteps: n - 1)   // offset inside the block added at step n
                p = 2 * n - 2 - k                       // the earlier position this character was copied from
            }
            return seed[p]
        }

        return String((start...start + passwordLength - 1).map { character(at: $0 - 1) })
    }
}
