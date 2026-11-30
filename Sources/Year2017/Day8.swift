/// Day 8: I Heard You Like Registers.
///
/// Each instruction increases or decreases a register, but only if a condition on a (possibly
/// different) register holds. Registers start at zero. Part 1 asks for the largest value in any
/// register at the end, and part 2 for the largest value any register ever held. Both come from a
/// single run of the program.
public struct Day8 {
    public init() {}

    /// Part 1: the largest value in any register once all the instructions have run.
    public func part1(_ input: [String]) -> Int {
        run(parse(input)).registers.values.max() ?? 0
    }

    /// Part 2: the largest value held by any register at any point while running.
    public func part2(_ input: [String]) -> Int {
        run(parse(input)).highest
    }

    /// Executes every instruction whose condition passes, returning the final registers and the
    /// highest value written along the way.
    private func run(_ instructions: [Instruction]) -> (registers: [String: Int], highest: Int) {
        var registers = [String: Int]()
        var highest = 0

        for instruction in instructions {
            let tested = registers[instruction.conditionRegister, default: 0]
            guard instruction.comparison.isTrue(tested, instruction.conditionValue) else { continue }

            let value = registers[instruction.register, default: 0] + instruction.change
            registers[instruction.register] = value
            highest = max(highest, value)
        }

        return (registers, highest)
    }

    /// Comparisons that can appear in an instruction's `if` condition.
    enum Comparison: String {
        case greaterThan = ">"
        case lessThan = "<"
        case equal = "=="
        case greaterThanOrEqual = ">="
        case lessThanOrEqual = "<="
        case notEqual = "!="

        func isTrue(_ lhs: Int, _ rhs: Int) -> Bool {
            switch self {
            case .greaterThan: lhs > rhs
            case .lessThan: lhs < rhs
            case .equal: lhs == rhs
            case .greaterThanOrEqual: lhs >= rhs
            case .lessThanOrEqual: lhs <= rhs
            case .notEqual: lhs != rhs
            }
        }
    }

    /// A line such as `b inc 5 if a > 1`. `inc` and `dec` are folded into a signed `change`.
    struct Instruction {
        let register: String
        let change: Int
        let conditionRegister: String
        let comparison: Comparison
        let conditionValue: Int

        init?(_ line: String) {
            let parts = line.split(separator: " ").map(String.init)
            guard parts.count == 7,
                  let amount = Int(parts[2]),
                  let comparison = Comparison(rawValue: parts[5]),
                  let conditionValue = Int(parts[6])
            else { return nil }

            switch parts[1] {
            case "inc": change = amount
            case "dec": change = -amount
            default: return nil
            }

            register = parts[0]
            conditionRegister = parts[4]
            self.comparison = comparison
            self.conditionValue = conditionValue
        }
    }
}

extension Day8 {
    func parse(_ input: [String]) -> [Instruction] {
        input.compactMap(Instruction.init)
    }
}
