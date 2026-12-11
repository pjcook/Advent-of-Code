import StandardLibraries

/// Day 11 of Advent of Code 2026.
///
/// Awaiting a solution: this is a placeholder template and both parts currently return `0`.
public struct Day11 {
    public init() {}

    /// Part 1: not yet solved.
    public func part1(_ input: [String]) -> Int {
        calculate(2026, with: input)
    }

    /// Part 2: not yet solved.
    public func part2(_ input: [String]) -> Int {
        let instructions = input.map(Instruction.init).reversed()
        var results = [2026...2026]

        for instruction in instructions {
            results = instruction.reverse(with: results)
        }

        return results.reduce(0) { $0 + $1.count }
    }

    public func calculate(_ i: Int, with input: [String]) -> Int {
        input.map(Instruction.init).reduce(i) {
            $1.execute(acc: $0)
        }
    }

    public func calculateDebug(_ acc: Int, with input: [String]) -> Int {
        var total = acc

        for instruction in input.map(Instruction.init) {
            total = instruction.execute(acc: total)
            print(total)
        }

        return total
    }
}

extension Day11 {
    struct Instruction {
        enum InstructionType {
            case acc
            case integer(Int)

            func value(for acc: Int) -> Int {
                switch self {
                    case .acc: acc
                    case let .integer(value): value
                }
            }
        }

        enum Adder: String {
            case add = "+"
            case subtract = "-"

            func sum(a: Int, b: Int) -> Int {
                switch self {
                    case .add: a + b
                    case .subtract: a - b
                }
            }

            func reverseSum(a: Int, b: Int) -> Int {
                switch self {
                    case .add: a - b
                    case .subtract: a + b
                }
            }
        }

        enum Check: String {
            case lessThan = "<"
            case greaterThan = ">"

            func isValid(a: Int, b: Int) -> Bool {
                switch self {
                    case .lessThan: a < b
                    case .greaterThan: a > b
                }
            }

            /// The part of `range` whose values do (`valid == true`) or don't (`valid == false`)
            /// satisfy the check against `limit`, or `nil` if no values remain.
            func restrict(_ range: ClosedRange<Int>, to limit: Int, valid: Bool) -> ClosedRange<Int>? {
                var lower = range.lowerBound
                var upper = range.upperBound

                switch (self, valid) {
                    case (.lessThan, true): upper = min(upper, limit - 1)
                    case (.lessThan, false): lower = max(lower, limit)
                    case (.greaterThan, true): lower = max(lower, limit + 1)
                    case (.greaterThan, false): upper = min(upper, limit)
                }

                return lower <= upper ? lower...upper : nil
            }
        }

        let a: InstructionType
        let adder: Adder
        let b: InstructionType
        let check: Check?
        let d: InstructionType?

        init(_ input: String) {
            // parts[2], parts[3], parts[4], parts[6], parts[7], parts[8]
            let parts = input.split(separator: " ")
            self.a = parts[2] == "acc" ? .acc : .integer(Int(String(parts[2]))!)
            self.b = parts[4] == "acc" ? .acc : .integer(Int(String(parts[4]))!)
            self.adder = Adder(rawValue: String(parts[3]))!

            if parts.count > 5 {
                self.d = parts[8] == "acc" ? .acc : .integer(Int(String(parts[8]))!)
                self.check = Check(rawValue: String(parts[7]))!
            } else {
                self.d = nil
                self.check = nil
            }
        }

        func execute(acc: Int) -> Int {
            if let check, let d {
                if check.isValid(a: acc, b: d.value(for: acc)) {
                    return adder.sum(a: a.value(for: acc), b: b.value(for: acc))
                }
                return acc
            }

            return adder.sum(a: a.value(for: acc), b: b.value(for: acc))
        }

        /// The accumulator value before this instruction's operation ran, given the value after it.
        ///
        /// Which operand is `acc` determines the inverse:
        /// - `acc + X` inverts to `y - X`, and `acc - X` to `y + X`.
        /// - `X + acc` inverts to `y - X`, and `X - acc` to `X - y`.
        private func inverse(of y: Int) -> Int {
            if case .acc = a {
                return adder.reverseSum(a: y, b: b.value(for: y))
            }

            switch adder {
                case .add: return y - a.value(for: y)
                case .subtract: return a.value(for: y) - y
            }
        }

        /// The range of accumulator values before this instruction's operation ran, given the range
        /// after it.
        ///
        /// The operation is a shift or a reflection, so a range always maps to a single range.
        /// A reflection reverses the order, so the endpoints are sorted again.
        private func inverse(of range: ClosedRange<Int>) -> ClosedRange<Int> {
            let first = inverse(of: range.lowerBound)
            let second = inverse(of: range.upperBound)
            return min(first, second)...max(first, second)
        }

        /// Every accumulator value that this instruction turns into a value in one of `ranges`.
        ///
        /// The result is sorted, with overlapping and adjacent ranges merged.
        func reverse(with ranges: [ClosedRange<Int>]) -> [ClosedRange<Int>] {
            guard let check, let d else {
                return Self.merged(ranges.map(inverse(of:)))
            }

            // The condition's threshold is always a constant, so the accumulator value is unused.
            let limit = d.value(for: 0)
            var output = [ClosedRange<Int>]()

            for range in ranges {
                // Skipped: acc was already in the range, and the condition was false for it.
                if let skipped = check.restrict(range, to: limit, valid: false) {
                    output.append(skipped)
                }

                // Executed: acc was the inverse of the range, and the condition was true for it.
                if let executed = check.restrict(inverse(of: range), to: limit, valid: true) {
                    output.append(executed)
                }
            }

            return Self.merged(output)
        }

        /// Sorts `ranges` and merges any that overlap or sit next to each other.
        private static func merged(_ ranges: [ClosedRange<Int>]) -> [ClosedRange<Int>] {
            var result = [ClosedRange<Int>]()

            for range in ranges.sorted(by: { $0.lowerBound < $1.lowerBound }) {
                if let last = result.last, range.lowerBound <= last.upperBound + 1 {
                    result[result.count - 1] = last.lowerBound...max(last.upperBound, range.upperBound)
                } else {
                    result.append(range)
                }
            }

            return result
        }
    }
}
