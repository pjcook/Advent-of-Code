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
        var results = [2026]

        for instruction in instructions {
            results = instruction.reverse(with: results)
        }

        return results.count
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

        /// Every accumulator value that this instruction turns into one of `options`.
        func reverse(with options: [Int]) -> [Int] {
            guard let check, let d else {
                return options.map(inverse(of:))
            }

            var output = [Int]()

            for y in options {
                // Skipped: acc was already y, and the condition was false for it.
                if !check.isValid(a: y, b: d.value(for: y)) {
                    output.append(y)
                }

                // Executed: acc was the inverse of y, and the condition was true for it.
                let x = inverse(of: y)
                if check.isValid(a: x, b: d.value(for: x)) {
                    output.append(x)
                }
            }

            return output
        }
    }
}
