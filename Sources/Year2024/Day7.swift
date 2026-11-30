import StandardLibraries

/// One calibration equation: a target `result` and the `values` that must produce it.
public struct Day7Item {
    /// The operators that can be placed between the values.
    public enum Operators {
        case addition
        case multiply
        case concatenate

        /// Applies the operator to two numbers.
        ///
        /// Concatenation joins the digits of `b` onto `a`, which is `a * 10^digits(b) + b`.
        func eval(_ a: Int, _ b: Int) -> Int {
            switch self {
            case .addition:
                return a + b
            case .multiply:
                return a * b
            case .concatenate:
                var scale = 10
                while scale <= b { scale *= 10 }
                return a * scale + b
            }
        }
    }

    public let result: Int
    public let values: [Int]

    /// Reads a line such as `190: 10 19`.
    public init(_ input: String) {
        let components = input.split(whereSeparator: { $0 == ":" || $0 == " " }).compactMap { Int($0) }
        result = components.first ?? 0
        values = Array(components.dropFirst())
    }

    /// Whether the values, combined left to right with some choice of `operators`, give the result.
    ///
    /// Operators are evaluated left to right, so we keep the set of every total reachable so far.
    /// None of the operators can make a number smaller, so any total already above the target is
    /// dropped, which stops the search growing exponentially.
    public func isValid(with operators: [Operators]) -> Bool {
        guard let first = values.first else { return false }
        var totals = [first]

        for next in values.dropFirst() {
            totals = totals.flatMap { total in
                operators.map { $0.eval(total, next) }
            }
            .filter { $0 <= result }
        }

        return totals.contains(result)
    }
}

/// Day 7: Bridge Repair.
///
/// Each line gives a target and a list of numbers. Operators are placed between the numbers and
/// evaluated left to right (ignoring normal precedence). Part 1 allows `+` and `*`; part 2 adds
/// concatenation. The answer is the sum of the targets of the equations that can be made true.
public struct Day7 {
    public init() {}

    /// Part 1: the total of the solvable targets using addition and multiplication.
    public func part1(_ input: [String]) -> Int {
        evaluate(input, operators: [.addition, .multiply])
    }

    /// Part 2: the total of the solvable targets when concatenation is also allowed.
    public func part2(_ input: [String]) -> Int {
        evaluate(input, operators: [.addition, .multiply, .concatenate])
    }

    private func evaluate(_ input: [String], operators: [Day7Item.Operators]) -> Int {
        input
            .filter { !$0.isEmpty }
            .map(Day7Item.init)
            .filter { $0.isValid(with: operators) }
            .reduce(0) { $0 + $1.result }
    }
}
