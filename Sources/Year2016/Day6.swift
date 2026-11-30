/// Day 6: Signals and Noise.
///
/// Repeating a message many times over a noisy channel means that, for each character position,
/// the right letter is the most frequent one in that column (part 1), or, with the modified
/// repetition code, the least frequent one (part 2).
public struct Day6 {
    public init() {}

    /// Part 1: the most common character in each column.
    public func part1(_ input: [String]) -> String {
        decode(input) { $0.value > $1.value }
    }

    /// Part 2: the least common character in each column.
    public func part2(_ input: [String]) -> String {
        decode(input) { $0.value < $1.value }
    }

    /// Counts the letters in each column and picks the winner of each by `isPreferred`.
    ///
    /// Ties are broken alphabetically so the result never depends on dictionary ordering.
    private func decode(_ input: [String], isPreferred: ((key: Character, value: Int), (key: Character, value: Int)) -> Bool) -> String {
        let width = input.first?.count ?? 0
        var columns = [[Character: Int]](repeating: [:], count: width)

        for row in input {
            for (index, letter) in row.enumerated() {
                columns[index][letter, default: 0] += 1
            }
        }

        return String(columns.compactMap { counts in
            counts.min { lhs, rhs in
                isPreferred(lhs, rhs) || (!isPreferred(rhs, lhs) && lhs.key < rhs.key)
            }?.key
        })
    }
}
