/// Day 2: Inventory Management System.
///
/// Part 1 is a checksum: the number of box IDs containing some letter exactly twice multiplied by
/// the number containing some letter exactly three times. Part 2 finds the two IDs that differ in
/// exactly one position and returns the letters they have in common.

/// Part 1: (IDs with a doubled letter) x (IDs with a tripled letter).
///
/// Each ID is reduced to a count per letter; an ID contributes at most once to each total no
/// matter how many letters repeat that often.
public func calculateChecksum(_ data: [String]) -> Int {
    let letterCounts = data.map { id in
        id.reduce(into: [Character: Int]()) { counts, letter in counts[letter, default: 0] += 1 }
    }
    let pairs = letterCounts.count { $0.values.contains(2) }
    let triples = letterCounts.count { $0.values.contains(3) }
    return pairs * triples
}

/// Part 2: the letters shared by the only two IDs that differ at exactly one position.
///
/// Every pair of IDs is compared (the input is small), and the first pair with exactly one
/// difference gives the answer. Returns an empty string if no such pair exists.
public func matchBoxIDs(_ data: [String]) -> String {
    for (index, id) in data.enumerated() {
        for other in data[(index + 1)...] where differenceCount(id, other) == 1 {
            return commonCharacters(id, other)
        }
    }
    return ""
}

/// How many positions differ between the two strings, giving up once a second difference is
/// found because only "exactly one" matters.
private func differenceCount(_ first: String, _ second: String) -> Int {
    var count = 0
    for (a, b) in zip(first, second) where a != b {
        count += 1
        if count > 1 { break }
    }
    return count
}

/// The characters that are the same at the same position in both strings.
private func commonCharacters(_ first: String, _ second: String) -> String {
    String(zip(first, second).filter { $0 == $1 }.map(\.0))
}
