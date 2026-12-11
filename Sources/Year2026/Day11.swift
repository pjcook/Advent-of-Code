import StandardLibraries

/// Day 11 of Advent of Code 2026: Sprawling Warehouse.
///
/// The input is a program for a machine with a single register, the accumulator (`acc`). Each line
/// is one instruction of the form `acc = acc + X` or `acc = X - acc`, optionally followed by
/// `if acc < Y` or `if acc > Y`, in which case the instruction only runs when the condition holds.
///
/// - Part 1 runs the program forwards from `2026`.
/// - Part 2 runs it backwards to count every starting value that finishes with `2026`.
public struct Day11 {
    public init() {}

    /// Part 1: the accumulator after running the program with a starting value of `2026`.
    public func part1(_ input: [String]) -> Int {
        calculate(2026, with: input)
    }

    /// Part 2: how many starting values leave `2026` in the accumulator.
    ///
    /// Works backwards through the program, tracking every accumulator value that could lead to
    /// `2026` as a list of ranges. Each conditional instruction can double the number of
    /// candidates, so storing individual values would run out of memory; ranges stay compact
    /// because the shifts and reflections that make up the program keep consecutive values together.
    public func part2(_ input: [String]) -> Int {
        let instructions = input.map(Instruction.init).reversed()
        var candidates = [2026...2026]

        for instruction in instructions {
            candidates = instruction.reverse(with: candidates)
        }

        return candidates.reduce(0) { $0 + $1.count }
    }

    /// Runs the program from top to bottom with `acc` as the starting value.
    public func calculate(_ acc: Int, with input: [String]) -> Int {
        input.map(Instruction.init).reduce(acc) {
            $1.execute(acc: $0)
        }
    }
}

extension Day11 {
    /// One line of the program, such as `acc = 1538 - acc if acc > 1055`.
    struct Instruction {
        /// An operand of the arithmetic: either the accumulator itself or a constant.
        enum Operand {
            case acc
            case integer(Int)

            /// The operand's value when the accumulator holds `acc`.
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
        }

        /// The comparison in the optional `if acc < Y` / `if acc > Y` condition.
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

        /// The left operand of `acc = a <adder> b`.
        let a: Operand
        let adder: Adder
        /// The right operand of `acc = a <adder> b`.
        let b: Operand
        /// The comparison of the `if` condition, or `nil` if the instruction is unconditional.
        let check: Check?
        /// The value the accumulator is compared against, or `nil` if the instruction is
        /// unconditional.
        let d: Operand?

        /// Parses a line such as `acc = acc + 48 if acc < 460`.
        ///
        /// Split on spaces, the pieces are `acc`, `=`, `a`, `adder`, `b` and then, for a
        /// conditional instruction, `if`, `acc`, `check`, `d`.
        init(_ input: String) {
            let parts = input.split(separator: " ")
            self.a = Self.operand(parts[2])
            self.adder = Adder(rawValue: String(parts[3]))!
            self.b = Self.operand(parts[4])

            if parts.count > 5 {
                self.check = Check(rawValue: String(parts[7]))!
                self.d = Self.operand(parts[8])
            } else {
                self.check = nil
                self.d = nil
            }
        }

        private static func operand(_ text: Substring) -> Operand {
            text == "acc" ? .acc : .integer(Int(String(text))!)
        }

        // MARK: Running forwards

        /// The accumulator after running this instruction when it currently holds `acc`.
        func execute(acc: Int) -> Int {
            if let check, let d, !check.isValid(a: acc, b: d.value(for: acc)) {
                return acc
            }

            return adder.sum(a: a.value(for: acc), b: b.value(for: acc))
        }

        // MARK: Running backwards

        /// Every accumulator value that this instruction turns into a value in one of `ranges`.
        ///
        /// A conditional instruction can arrive at a value in two ways, so each range is split:
        /// - **Skipped:** the accumulator already held the value, and the condition was false.
        /// - **Executed:** the accumulator held the value's inverse, and the condition was true.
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
                if let skipped = check.restrict(range, to: limit, valid: false) {
                    output.append(skipped)
                }

                if let executed = check.restrict(inverse(of: range), to: limit, valid: true) {
                    output.append(executed)
                }
            }

            return Self.merged(output)
        }

        /// The accumulator value before this instruction's operation ran, given the value after it.
        ///
        /// Which operand is `acc` determines the inverse:
        /// - `acc + X` inverts to `y - X`, and `acc - X` to `y + X`.
        /// - `X + acc` inverts to `y - X`, and `X - acc` to `X - y`.
        private func inverse(of y: Int) -> Int {
            if case .acc = a {
                switch adder {
                    case .add: return y - b.value(for: y)
                    case .subtract: return y + b.value(for: y)
                }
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
