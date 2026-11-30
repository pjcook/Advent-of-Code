import StandardLibraries

/// Day 5: Doesn't He Have Intern-Elves For This?
///
/// Santa needs to know how many strings in a list are "nice". Each part defines "nice" with a
/// different set of rules, and each rule can be checked with a single pass over the characters.
public struct Day5 {
    public init() {}

    private let vowels: Set<Character> = ["a", "e", "i", "o", "u"]
    private let disallowedPairs: Set<String> = ["ab", "cd", "pq", "xy"]

    /// Part 1: how many strings are nice under the original rules?
    public func part1(_ input: [String]) -> Int {
        input.filter(isNiceString_part1).count
    }

    /// Part 1 rules. A string is nice if it:
    /// - contains at least three vowels (`aeiou`),
    /// - contains at least one letter that appears twice in a row (such as `xx`), and
    /// - does not contain `ab`, `cd`, `pq` or `xy`.
    ///
    /// Looking at each adjacent pair of letters is enough to test the last two rules, and the
    /// vowel count is accumulated along the way.
    public func isNiceString_part1(_ value: String) -> Bool {
        let letters = Array(value)
        let vowelCount = letters.filter(vowels.contains).count
        var hasDouble = false

        for (previous, current) in zip(letters, letters.dropFirst()) {
            if disallowedPairs.contains(String([previous, current])) {
                return false
            }
            if previous == current {
                hasDouble = true
            }
        }

        return hasDouble && vowelCount >= 3
    }

    /// Part 2: how many strings are nice under the revised rules?
    public func part2(_ input: [String]) -> Int {
        input.filter(isNiceString_part2).count
    }

    /// Part 2 rules. A string is nice if it:
    /// - contains a pair of letters that appears at least twice without overlapping
    ///   (`xyxy` and `aabcdefgaa` qualify, `aaa` does not), and
    /// - contains a letter that repeats with exactly one letter between (`xyx`, `efe`, even `aaa`).
    ///
    /// For the first rule, `firstSeen` remembers the index where each pair first started. A pair
    /// starting at least two positions after that cannot overlap with its first appearance.
    public func isNiceString_part2(_ value: String) -> Bool {
        let letters = Array(value)
        var firstSeen = [String: Int]()
        var hasNonOverlappingPair = false
        var hasSplitRepeat = false

        for index in letters.indices {
            if index >= 2 && letters[index] == letters[index - 2] {
                hasSplitRepeat = true
            }

            if index >= 1 {
                let pair = String([letters[index - 1], letters[index]])
                if let first = firstSeen[pair] {
                    if first <= index - 3 { hasNonOverlappingPair = true }
                } else {
                    firstSeen[pair] = index - 1
                }
            }
        }

        return hasNonOverlappingPair && hasSplitRepeat
    }
}
