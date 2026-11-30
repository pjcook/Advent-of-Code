import StandardLibraries

/// Day 6: Trash Compactor.
///
/// A worksheet of maths problems is laid out in columns. Each problem is a block of numbers with
/// an operator (`+` or `*`) on the bottom line, and the answer is the total of every problem's
/// result. Parts 1 and 2 differ only in how the numbers are read out of the blocks.
public struct Day6 {
    public init() {}

    private enum Operation {
        case add
        case multiply

        init(_ symbol: Character) {
            self = symbol == "*" ? .multiply : .add
        }

        /// The result of applying the operation to every value.
        func apply(to values: [Int]) -> Int {
            switch self {
                case .add: values.reduce(0, +)
                case .multiply: values.reduce(1, *)
            }
        }
    }

    /// Part 1: numbers are read across the rows, so each problem is one column of whitespace
    /// separated numbers.
    public func part1(_ input: [String]) -> Int {
        guard let operatorLine = input.last else { return 0 }

        let rows = input.dropLast().map { $0.split(separator: " ").compactMap { Int($0) } }
        let operations = operatorLine.split(separator: " ").compactMap(\.first).map(Operation.init)

        return operations.indices.reduce(0) { total, column in
            total + operations[column].apply(to: rows.compactMap { $0.indices.contains(column) ? $0[column] : nil })
        }
    }

    /// Part 2: numbers are read down the columns of characters, with the most significant digit
    /// at the top.
    ///
    /// The lines are padded to the same width and each character column is read top to bottom as
    /// one number. A column containing only spaces separates one problem from the next, and the
    /// operator for a problem sits somewhere in the bottom line within the problem's columns.
    public func part2(_ input: [String]) -> Int {
        guard let operatorLine = input.last else { return 0 }

        let width = input.map(\.count).max() ?? 0
        let rows = input.dropLast().map { padded($0, to: width) }
        let operators = padded(operatorLine, to: width)

        var total = 0
        var values: [Int] = []
        var operation = Operation.add

        for column in 0..<width {
            let digits = rows.compactMap { $0[column].wholeNumberValue }

            if digits.isEmpty {
                // A blank column ends the current problem.
                total += operation.apply(to: values)
                values.removeAll()
                continue
            }

            values.append(digits.reduce(0) { $0 * 10 + $1 })
            if operators[column] != " " {
                operation = Operation(operators[column])
            }
        }

        return total + operation.apply(to: values)
    }

    /// The characters of `line`, extended with spaces to `width`.
    private func padded(_ line: String, to width: Int) -> [Character] {
        Array(line) + Array(repeating: " ", count: width - line.count)
    }
}
