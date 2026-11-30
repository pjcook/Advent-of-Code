import Foundation

/// Day 7: Handy Haversacks.
///
/// Each rule says what a coloured bag must contain, e.g.
/// `light red bags contain 1 bright white bag, 2 muted yellow bags.` The rules form a directed
/// graph from each bag colour to the colours it holds (it has no cycles).
///
/// Part 1 counts how many bag colours can eventually contain a shiny gold bag. Part 2 counts how
/// many bags a single shiny gold bag must contain in total, counting nested bags.
public struct Day7 {
    public init() {}

    /// Part 1: how many different bag colours can contain `color`, directly or indirectly.
    ///
    /// For each rule, a memoised depth-first search asks whether `color` appears anywhere
    /// inside it; the answers are cached per colour so each rule is explored once.
    public func part1(_ input: [String], color: String = "shiny gold") -> Int {
        let contents = Dictionary(
            parse(input).map { ($0.color, $0.contents) },
            uniquingKeysWith: { first, _ in first }
        )
        var cache = [String: Bool]()

        func canContain(_ outer: String) -> Bool {
            if let known = cache[outer] { return known }
            let result = (contents[outer] ?? []).contains { bag in
                bag.color == color || canContain(bag.color)
            }
            cache[outer] = result
            return result
        }

        return contents.keys.count { canContain($0) }
    }

    /// Part 2: how many individual bags are required inside a single `color` bag.
    ///
    /// A bag holds its direct contents, and each of those bags in turn holds its own contents, so
    /// the total for a colour is `1 + sum(count * total(inner colour))`. The leading 1 counts the
    /// bag itself, which is removed at the end because the outer bag is not "inside" itself.
    public func part2(_ input: [String], color: String = "shiny gold") -> Int {
        let contents = Dictionary(
            parse(input).map { ($0.color, $0.contents) },
            uniquingKeysWith: { first, _ in first }
        )
        var cache = [String: Int]()

        func totalBags(_ outer: String) -> Int {
            if let known = cache[outer] { return known }
            let total = (contents[outer] ?? []).reduce(1) { $0 + $1.count * totalBags($1.color) }
            cache[outer] = total
            return total
        }

        return totalBags(color) - 1
    }

    /// Part 1 alternative: search *upwards* from `color` instead of downwards from every rule.
    ///
    /// Starting from the target colour, repeatedly add every rule whose contents mention a colour
    /// already found. When nothing new is added, the set holds all colours that can contain it.
    public func part1_v2(_ input: [String], color: String = "shiny gold") -> Int {
        let rules = parse(input)
        var found = Set<String>()
        var frontier = [color]

        while let current = frontier.popLast() {
            for rule in rules where rule.contents.contains(where: { $0.color == current }) {
                if found.insert(rule.color).inserted {
                    frontier.append(rule.color)
                }
            }
        }

        return found.count
    }

    /// Parses every line into a ``Rule`` by splitting on spaces.
    ///
    /// A line reads `<adjective> <colour> bags contain <n> <adj> <colour> bag(s), ...`, so after the
    /// first four words the contents come in groups of four words (count, adjective, colour, "bag(s),").
    /// `no other bags` has fewer than four words left and so produces no contents.
    public func parse(_ input: [String]) -> [Rule] {
        input.map { line in
            let words = line.split(separator: " ").map(String.init)
            let contents = stride(from: 4, to: words.count, by: 4).compactMap { index -> ContentBag? in
                guard index + 4 <= words.count, let count = Int(words[index]) else { return nil }
                return ContentBag(count: count, color: words[index + 1] + " " + words[index + 2])
            }
            return Rule(color: words[0] + " " + words[1], contents: contents)
        }
    }
}

extension Day7 {
    /// Matches the bag colour at the start of a rule line.
    public static let ruleRegex = try! NSRegularExpression(pattern: "^([a-z]+)\\s([a-z]+)")
    /// Matches one `count adjective colour` entry in a rule's contents.
    public static let contentRegex = try! NSRegularExpression(pattern: "([0-9]+)\\s([a-z]+)\\s([a-z]+)")

    /// A rule: a bag colour and the bags it must contain.
    public struct Rule: Hashable {
        public let color: String
        public let contents: [ContentBag]

        /// Parses a rule using the regular expressions above.
        public init(_ input: String) {
            let range = NSRange(location: 0, length: input.utf16.count)
            let rule = Day7.ruleRegex.firstMatch(in: input, options: [], range: range)
            let bagContents = Day7.contentRegex.matches(in: input, options: [], range: range)
            color = rule.flatMap { Range($0.range, in: input) }.map { String(input[$0]) } ?? ""
            contents = bagContents
                .compactMap { Range($0.range, in: input) }
                .map { ContentBag(String(input[$0])) }
        }

        public init(color: String, contents: [ContentBag] = []) {
            self.color = color
            self.contents = contents
        }
    }

    /// A quantity of bags of one colour inside a rule.
    public struct ContentBag: Hashable {
        public let color: String
        public let count: Int

        /// Parses text such as `2 muted yellow` (a count, a space, then the colour).
        public init(_ input: String) {
            let parts = input.split(separator: " ", maxSplits: 1)
            count = parts.first.flatMap { Int($0) } ?? 0
            color = parts.count > 1 ? String(parts[1]) : ""
        }

        public init(count: Int, color: String) {
            self.count = count
            self.color = color
        }
    }
}
