/// Day 3: Rucksack Reorganization.
///
/// Each rucksack line holds item types (letters), each with a priority: `a`-`z` are 1-26 and
/// `A`-`Z` are 27-52. Part 1 finds the one item type shared by both halves of each rucksack;
/// part 2 finds the one type shared by each consecutive group of three rucksacks. Both are set
/// intersections.
public struct Day3 {
    public init() {}

    /// The priority of each item type: its position in `a...zA...Z`, counting from 1.
    public let lookup: [Character: Int] = {
        let letters = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ"
        return Dictionary(uniqueKeysWithValues: zip(letters, 1...))
    }()

    /// Part 1: the total priority of the item type common to both compartments of each rucksack.
    ///
    /// Each line splits into two equal halves that share exactly one item type.
    public func part1(_ input: [String]) -> Int {
        input.reduce(0) { total, line in
            let half = line.count / 2
            let common = Set(line.prefix(half)).intersection(line.suffix(half))
            return total + priority(of: common)
        }
    }

    /// Part 2: the total priority of the badge, the one item type common to each group of three
    /// consecutive rucksacks.
    public func part2(_ input: [String]) -> Int {
        stride(from: 0, to: input.count - 2, by: 3).reduce(0) { total, index in
            let common = Set(input[index])
                .intersection(input[index + 1])
                .intersection(input[index + 2])
            return total + priority(of: common)
        }
    }

    /// The priority of the single item type in `items`, or 0 if there isn't exactly one.
    private func priority(of items: Set<Character>) -> Int {
        guard items.count == 1, let item = items.first else { return 0 }
        return lookup[item, default: 0]
    }
}
