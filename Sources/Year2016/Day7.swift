/// Day 7: Internet Protocol Version 7.
///
/// Each address is split into "supernet" parts (outside square brackets) and "hypernet" parts
/// (inside them). Part 1 looks for ABBA sequences, part 2 for ABA/BAB pairs.
public struct Day7 {
    public init() {}

    /// Part 1: how many addresses support TLS - an ABBA in a supernet part and none in any
    /// hypernet part.
    public func part1(_ input: [String]) -> Int {
        parse(input).count { address in
            !address.hypernets.contains(where: hasABBA) && address.supernets.contains(where: hasABBA)
        }
    }

    /// Part 2: how many addresses support SSL - an `aba` in a supernet part with a matching
    /// `bab` in a hypernet part.
    ///
    /// Every hypernet `aba` is flipped into the `bab` it needs, so support is a set intersection.
    public func part2(_ input: [String]) -> Int {
        parse(input).count { address in
            let needed = Set(address.hypernets.flatMap(findABA).map { String([$0[1], $0[0], $0[1]]) })
            let present = Set(address.supernets.flatMap(findABA).map { String($0) })
            return !needed.isDisjoint(with: present)
        }
    }

    /// An address split into the parts outside and inside square brackets.
    struct Address {
        var supernets: [[Character]] = []
        var hypernets: [[Character]] = []
    }
}

extension Day7 {
    /// Every `aba` (two equal letters either side of a different one) in `word`.
    func findABA(_ word: [Character]) -> [[Character]] {
        guard word.count >= 3 else { return [] }
        return (2..<word.count).compactMap { index in
            let (a, b, c) = (word[index - 2], word[index - 1], word[index])
            return a == c && a != b ? [a, b, c] : nil
        }
    }

    /// Whether `word` contains an ABBA: a pair of different letters followed by the same pair
    /// reversed, such as `xyyx`.
    func hasABBA(_ word: [Character]) -> Bool {
        guard word.count >= 4 else { return false }
        return (3..<word.count).contains { index in
            word[index - 3] == word[index] && word[index - 2] == word[index - 1] && word[index] != word[index - 1]
        }
    }

    /// Splits each line on the square brackets, alternating outside and inside parts.
    func parse(_ input: [String]) -> [Address] {
        input.map { line in
            var address = Address()
            var word = [Character]()
            var isInside = false

            for character in line {
                if character == "[" || character == "]" {
                    if isInside { address.hypernets.append(word) } else { address.supernets.append(word) }
                    word = []
                    isInside.toggle()
                } else {
                    word.append(character)
                }
            }

            address.supernets.append(word)
            return address
        }
    }
}
