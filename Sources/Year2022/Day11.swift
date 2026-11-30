/// Day 11: Monkey in the Middle.
///
/// Monkeys pass items between themselves, each item carrying a "worry level". On a monkey's turn
/// it inspects each item it holds in order: the worry level is changed by the monkey's operation,
/// reduced by a rule that depends on the part, and the item is thrown to one of two other monkeys
/// depending on whether it is divisible by the monkey's test number. The answer is the product of
/// the two highest inspection counts after a number of rounds.
///
/// Part 1 plays 20 rounds, dividing worry by 3 after each inspection. Part 2 plays 10,000 rounds
/// with no division, so levels would overflow; instead they are reduced modulo the product of all
/// the monkeys' test divisors. That is safe because only divisibility by each divisor is ever
/// tested, and addition and multiplication behave the same modulo any multiple of a divisor.
public struct Day11 {
    public init() {}

    /// Part 1: monkey business after 20 rounds, with worry divided by 3 after each inspection.
    public func part1(_ monkeys: [Monkey]) -> Int {
        monkeyBusiness(monkeys, rounds: 20) { $0 / 3 }
    }

    /// Part 2: monkey business after 10,000 rounds, keeping worry levels small with a modulus.
    ///
    /// The modulus is the product of the divisors, which is also their least common multiple
    /// because the divisors in the puzzle input are all distinct primes.
    public func part2(_ monkeys: [Monkey]) -> Int {
        let modulus = monkeys.reduce(1) { $0 * $1.checkDivisor }
        return monkeyBusiness(monkeys, rounds: 10_000) { $0 % modulus }
    }

    /// Plays `rounds` rounds on a copy of `monkeys` (so the caller's monkeys are left untouched)
    /// and multiplies the two highest inspection counts.
    private func monkeyBusiness(_ monkeys: [Monkey], rounds: Int, reduceWorry: Monkey.ReduceWorry) -> Int {
        let game = monkeys.map { $0.copy() }

        for _ in 0..<rounds {
            for monkey in game {
                monkey.inspectItems(game, reduceWorry: reduceWorry)
            }
        }

        return game.map(\.inspectedCount).sorted(by: >).prefix(2).reduce(1, *)
    }

    /// A monkey, the items it currently holds and the rules for what it does with them.
    public final class Monkey {
        public typealias ReduceWorry = (Int) -> Int

        public var inspectedCount = 0
        public var list: [Int]
        public let operation: Operation
        public let checkDivisor: Int
        public let checkTrue: Int
        public let checkFalse: Int

        public init(inspectedCount: Int = 0, list: [Int], operation: Operation, checkDivisor: Int, checkTrue: Int, checkFalse: Int) {
            self.inspectedCount = inspectedCount
            self.list = list
            self.operation = operation
            self.checkDivisor = checkDivisor
            self.checkTrue = checkTrue
            self.checkFalse = checkFalse
        }

        /// An independent monkey with the same rules and items.
        func copy() -> Monkey {
            Monkey(inspectedCount: inspectedCount, list: list, operation: operation,
                   checkDivisor: checkDivisor, checkTrue: checkTrue, checkFalse: checkFalse)
        }

        /// Takes this monkey's turn: inspects every held item, in order, applying the operation and
        /// `reduceWorry`, then throws it to the monkey chosen by the divisibility test.
        public func inspectItems(_ monkeys: [Monkey], reduceWorry: ReduceWorry) {
            let itemsToInspect = list
            list = []

            for item in itemsToInspect {
                inspectedCount += 1
                let worryLevel = reduceWorry(operation.apply(to: item))
                let target = worryLevel.isMultiple(of: checkDivisor) ? checkTrue : checkFalse
                monkeys[target].list.append(worryLevel)
            }
        }
    }

    /// How a monkey changes the worry level of an item it inspects.
    public enum Operation: Equatable {
        case add(Int)
        case multiply(Int)
        /// `old * old`.
        case double

        func apply(to worryLevel: Int) -> Int {
            switch self {
            case .add(let value): worryLevel + value
            case .multiply(let value): worryLevel * value
            case .double: worryLevel * worryLevel
            }
        }
    }

    /// Reads the monkey descriptions. Each starts with a `Monkey N:` line followed by its
    /// starting items, operation, divisor test and the two target monkeys; incomplete
    /// descriptions are skipped.
    public func parse(_ lines: [String]) -> [Monkey] {
        lines.indices.compactMap { index -> Monkey? in
            guard lines[index].hasPrefix("Monkey"), index + 5 < lines.count else { return nil }
            let details = lines[(index + 1)...(index + 5)]
            return parseMonkey(Array(details))
        }
    }

    /// Builds one monkey from the five detail lines that follow its `Monkey N:` heading.
    private func parseMonkey(_ details: [String]) -> Monkey? {
        let items = details[0].split(separator: ":").last?
            .split(separator: ",")
            .compactMap { Int($0.trimmingCharacters(in: .whitespaces)) } ?? []

        let operationWords = details[1].split(separator: " ").suffix(2)
        guard let operation = parseOperation(Array(operationWords)),
              let checkDivisor = trailingNumber(details[2]),
              let checkTrue = trailingNumber(details[3]),
              let checkFalse = trailingNumber(details[4]) else { return nil }

        return Monkey(list: items, operation: operation, checkDivisor: checkDivisor,
                      checkTrue: checkTrue, checkFalse: checkFalse)
    }

    /// Reads an operator and operand such as `+ 6`, `* 19` or `* old`.
    private func parseOperation(_ words: [Substring]) -> Operation? {
        guard words.count == 2 else { return nil }
        switch (words[0], words[1]) {
        case ("*", "old"): return .double
        case ("*", _): return Int(words[1]).map(Operation.multiply)
        case ("+", _): return Int(words[1]).map(Operation.add)
        default: return nil
        }
    }

    /// The integer at the end of a line such as `Test: divisible by 23`.
    private func trailingNumber(_ line: String) -> Int? {
        line.split(separator: " ").last.flatMap { Int($0) }
    }
}
