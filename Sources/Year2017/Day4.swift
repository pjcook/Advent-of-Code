/// Day 4: High-Entropy Passphrases.
///
/// A passphrase is a line of space-separated words. Part 1 counts the passphrases that contain no
/// repeated word, and part 2 additionally rejects words that are anagrams of each other.
public struct Day4 {
    public init() {}

    /// Part 1: the number of passphrases with no duplicate words.
    public func part1(_ input: [String]) -> Int {
        input.count { isValid($0) { $0 } }
    }

    /// Part 2: the number of passphrases with no two words that are anagrams of each other.
    public func part2(_ input: [String]) -> Int {
        input.count { isValid($0) { String($0.sorted()) } }
    }

    /// A passphrase is valid when every word is unique once `normalise` has been applied to it.
    ///
    /// Sorting a word's letters gives the same key for all of its anagrams, so using that as the
    /// normalisation turns the "no anagrams" rule into a plain duplicate check.
    private func isValid(_ passphrase: String, normalise: (String) -> String) -> Bool {
        var seen = Set<String>()
        return passphrase.split(separator: " ").allSatisfy { word in
            seen.insert(normalise(String(word))).inserted
        }
    }
}
