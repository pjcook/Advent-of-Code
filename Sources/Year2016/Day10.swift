import StandardLibraries

/// Day 10: Balance Bots.
///
/// Bots hold microchips and, as soon as one holds two, it hands the lower chip and the higher chip
/// to the bots or output bins named in its rule. The whole factory is a simulation: keep a queue of
/// bots that are ready (holding two chips), let each one act, and queue any bot that becomes ready
/// as a result. The order bots act in does not change who ends up comparing which chips, because
/// every bot's rule sends each chip to a fixed place.
public struct Day10 {
    public init() {}

    /// Part 1: the number of the bot that compares the two chips in `find`.
    public func part1(_ input: [String], find: [Int]) -> Int {
        let target = find.sorted()
        let result = (try? run(input)) ?? Result()
        return result.comparisons.first { [$0.low, $0.high] == target }?.bot ?? -1
    }

    /// Part 2: the product of the chips in output bins 0, 1 and 2.
    public func part2(_ input: [String]) -> Int {
        let result = (try? run(input)) ?? Result()
        return [0, 1, 2].reduce(1) { $0 * result.outputs[$1, default: 1] }
    }

    /// Where a bot sends a chip.
    enum Destination {
        case bot(Int)
        case output(Int)
    }

    /// A bot's rule for where its lower and higher chips go.
    struct Rule {
        let low: Destination
        let high: Destination
    }

    /// One bot comparing two chips.
    struct Comparison {
        let bot: Int
        let low: Int
        let high: Int
    }

    /// Everything that happened when the factory ran to completion.
    struct Result {
        var comparisons: [Comparison] = []
        var outputs: [Int: Int] = [:]
    }

    /// Runs the factory until no bot holds two chips, recording every comparison and the chip
    /// that ended in each output bin.
    func run(_ input: [String]) throws -> Result {
        let (rules, starting) = try parse(input)
        var holding = starting
        var ready = Queue<Int>()
        for (bot, chips) in holding where chips.count == 2 { ready.enqueue(bot) }

        var result = Result()

        while let bot = ready.dequeue(), let rule = rules[bot] {
            let chips = holding[bot, default: []].sorted()
            holding[bot] = []
            result.comparisons.append(Comparison(bot: bot, low: chips[0], high: chips[1]))

            for (destination, chip) in [(rule.low, chips[0]), (rule.high, chips[1])] {
                switch destination {
                case let .output(index):
                    result.outputs[index] = chip
                case let .bot(target):
                    holding[target, default: []].append(chip)
                    if holding[target]?.count == 2 { ready.enqueue(target) }
                }
            }
        }

        return result
    }
}

extension Day10 {
    private static let valueRegex = try! RegularExpression(pattern: #"^value (\d+) goes to bot (\d+)$"#)
    private static let ruleRegex = try! RegularExpression(
        pattern: #"^bot (\d+) gives low to (bot|output) (\d+) and high to (bot|output) (\d+)$"#
    )

    /// Reads the rules for each bot and the chips each bot starts with.
    func parse(_ input: [String]) throws -> (rules: [Int: Rule], chips: [Int: [Int]]) {
        var rules = [Int: Rule]()
        var chips = [Int: [Int]]()

        for line in input where !line.isEmpty {
            if let match = try? Self.valueRegex.match(line) {
                chips[try match.integer(at: 1), default: []].append(try match.integer(at: 0))
            } else {
                let match = try Self.ruleRegex.match(line)
                rules[try match.integer(at: 0)] = Rule(
                    low: try destination(match.string(at: 1), match.integer(at: 2)),
                    high: try destination(match.string(at: 3), match.integer(at: 4))
                )
            }
        }

        return (rules, chips)
    }

    private func destination(_ kind: String, _ index: Int) -> Destination {
        kind == "bot" ? .bot(index) : .output(index)
    }
}
