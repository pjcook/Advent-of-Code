import Algorithms
import StandardLibraries

/// Day 5 of Advent of Code 2026.
///
/// Awaiting a solution: this is a placeholder template and both parts currently return `0`.
public struct Day5 {
    public init() {}

    /// Part 1: not yet solved.
    public func part1(_ input: String) -> Int {
        let keys = parse(input)
        let options = keys
        var results: Set<Int> = [0]

        for _ in 0..<3 {
            for value in results {
                for option in options {
                    let result = calculate([Input.integer(value), option])
                    if !results.contains(result) {
                        results.insert(result)
                    }
                }
            }
        }

        return results.reduce(0, +)
    }

    /// Part 2: not yet solved.
    public func part2(_ input: String) -> Int {
        let keys = parse(input)
        let options = keys
        var toProcess: Set<Int> = [0]
        var results = Set<Int>()

        while toProcess.isEmpty == false {
            let value = toProcess.removeFirst()
            for option in options {
                let result = calculate([Input.integer(value), option])
                if result <= 9999, !results.contains(result) {
                    toProcess.insert(result)
                    results.insert(result)
                }
            }
        }

        return results.reduce(0, +)
    }
}

extension Day5 {
    enum Input: Hashable, CustomStringConvertible {
        case integer(Int)
        case multiply(Int)
        case divide(Int)
        case replace(Int,Int)
        case octal
        case backspace

        var description: String {
            switch self {
                case .integer(let value):
                    String(value)
                case .multiply(let value):
                    "*\(value)"
                case .divide(let value):
                    "\\\(value)"
                case let .replace(a, b):
                    "\(a)->\(b)"
                case .octal:
                    "oct"
                case .backspace:
                    "bksp"
            }
        }
    }

    func calculate(_ input: [Input]) -> Int {
        var total = 0

        for i in input {
            let temp = switch i {
                case .integer(let value):
                    total == 0 ? value : total * 10 + value
                case .multiply(let value):
                    total * value
                case .divide(let value):
                    total / value
                case let .replace(a, b):
                    Int(String(total).replacingOccurrences(of: String(a), with: String(b))) ?? 0
                case .octal:
                    Int(String(total, radix: 8)) ?? 0
                case .backspace:
                    total / 10
            }
            if temp <= 9999 {
                total = temp
            }
        }

        return total
    }

    func parse(_ input: String) -> [Input] {
        let cleanInput = input
            .replacingOccurrences(of: "[", with: "")
            .replacingOccurrences(of: "]", with: "")
        let parts = cleanInput.components(separatedBy: " ")
        var output = Set<Input>()

        for part in parts {
            let characters = Array(String(part))
            guard characters.count > 1 else {
                output.insert(.integer(Int(String(characters.last!))!))
                continue
            }

            switch characters.first {
                case "*": output.insert(.multiply(Int(String(characters.last!))!))
                case "/": output.insert(.divide(Int(String(characters.last!))!))
                case "o": output.insert(.octal)
                case "b": output.insert(.backspace)
                default: // ->
                    output.insert(.replace(Int(String(characters.first!))!, Int(String(characters.last!))!))
            }
        }

        return Array(output)
    }
}
