import StandardLibraries

/// Day 5 of Advent of Code 2026: Rhythmic Factory.
///
/// A fancy microwave has a screen showing a number (initially `0`) and a set of unusual
/// buttons. The input lists the buttons, each in square brackets:
///
/// | Button  | Effect on the displayed value                                  |
/// |---------|----------------------------------------------------------------|
/// | `[A]`   | Appends the digit `A` (replaces the value if it is `0`)        |
/// | `[*A]`  | Multiplies the value by `A`                                    |
/// | `[/A]`  | Divides the value by `A`, rounding down                        |
/// | `[A->B]`| Replaces every digit `A` in the value with `B`                 |
/// | `[oct]` | Replaces the value with the digits of its octal representation |
/// | `[bksp]`| Removes the rightmost digit (a single digit becomes `0`)       |
///
/// - Part 1 sums every distinct number reachable in at most three button presses.
/// - Part 2 sums every distinct number reachable in any number of button presses. Here
///   the screen can only show four digits, so a button press that would take the value
///   above `9999` does nothing.
///
/// ## Approach
///
/// Every button is a pure function from one screen value to another, so the puzzle is a
/// search through the graph of screen values, where each button is an edge.
///
/// Part 1 expands the set of known values three times. Each pass presses every button on
/// every value found so far, so after pass `n` the set holds everything reachable in at
/// most `n` presses (`0` is included as it needs no presses).
///
/// Part 2 is a flood fill. It keeps a work list of values that have not had the buttons
/// pressed on them yet, and a set of every value seen. Because the screen is limited to
/// four digits there are only 10,000 possible values, so the search always finishes.
///
/// ## Complexity
///
/// Let `b` be the number of buttons and `v` the number of values (at most 10,000 in
/// part 2). Part 1 is O(3 · v · b) and part 2 is O(v · b), each button press being a
/// small amount of work on a short number.
public struct Day5 {
    public init() {}

    /// Part 1: the sum of every number reachable in at most three button presses.
    ///
    /// - Parameter input: The buttons, e.g. `[9] [*9] [/2] [1->9] [oct] [bksp]`.
    /// - Returns: The sum of the distinct reachable numbers.
    public func part1(_ input: String) -> Int {
        let buttons = parse(input)
        var results: Set<Int> = [0]

        // Each pass extends everything found so far by one more button press.
        for _ in 0..<3 {
            // Iterating `results` while inserting into it is safe as the loop works on a
            // copy, so values found in this pass are only expanded in the next one.
            for value in results {
                for button in buttons {
                    results.insert(press(button, on: value, limit: nil))
                }
            }
        }

        return results.reduce(0, +)
    }

    /// Part 2: the sum of every number reachable in any number of button presses.
    ///
    /// - Parameter input: The buttons, e.g. `[9] [*9] [/2] [1->9] [oct] [bksp]`.
    /// - Returns: The sum of the distinct reachable numbers.
    public func part2(_ input: String) -> Int {
        let buttons = parse(input)

        // Values whose buttons have not been pressed yet, and every value found so far
        var toProcess: Set<Int> = [0]
        var results: Set<Int> = [0]

        while toProcess.isEmpty == false {
            let value = toProcess.removeFirst()
            for button in buttons {
                let result = press(button, on: value, limit: Self.screenLimit)
                // `insert` reports whether the value was new, so each is only queued once.
                if results.insert(result).inserted {
                    toProcess.insert(result)
                }
            }
        }

        return results.reduce(0, +)
    }
}

extension Day5 {
    /// The largest value the four digit screen can show.
    private static let screenLimit = 9999

    /// A single button on the microwave.
    enum Input: Hashable {
        /// `[A]`: append a digit.
        case integer(Int)
        /// `[*A]`: multiply the value.
        case multiply(Int)
        /// `[/A]`: divide the value, rounding down.
        case divide(Int)
        /// `[A->B]`: replace every digit `A` with `B`.
        case replace(Int, Int)
        /// `[oct]`: show the value in octal.
        case octal
        /// `[bksp]`: remove the last digit.
        case backspace

        /// Creates a button from its label in the puzzle input, without the brackets.
        ///
        /// - Parameter label: The label, e.g. `*9`, `1->9`, `oct`.
        /// - Returns: The button, or `nil` if the label is not recognised.
        init?(label: String) {
            if label == "oct" {
                self = .octal
            } else if label == "bksp" {
                self = .backspace
            } else if label.hasPrefix("*"), let value = Int(label.dropFirst()) {
                self = .multiply(value)
            } else if label.hasPrefix("/"), let value = Int(label.dropFirst()) {
                self = .divide(value)
            } else if label.contains("->") {
                let digits = label.split(separator: "->").compactMap { Int($0) }
                guard digits.count == 2 else { return nil }
                self = .replace(digits[0], digits[1])
            } else if let value = Int(label) {
                self = .integer(value)
            } else {
                return nil
            }
        }
    }

    /// Presses one button.
    ///
    /// - Parameters:
    ///   - button: The button to press.
    ///   - total: The value currently on the screen.
    ///   - limit: The largest value the screen can show, or `nil` if there is no limit. If
    ///     the result would be larger the button does nothing.
    /// - Returns: The value on the screen after the press.
    func press(_ button: Input, on total: Int, limit: Int?) -> Int {
        let result = switch button {
            case .integer(let value):
                // A leading zero is replaced rather than appended to
                total == 0 ? value : total * 10 + value
            case .multiply(let value):
                total * value
            case .divide(let value):
                total / value
            case let .replace(a, b):
                // Leading zeros created by the replacement fall away when parsed back to
                // an `Int`, e.g. replacing 1 with 0 in 105 gives "005", which is 5.
                Int(String(total).replacing(String(a), with: String(b))) ?? 0
            case .octal:
                // The octal digits are then read as a decimal number
                Int(String(total, radix: 8)) ?? 0
            case .backspace:
                total / 10
        }

        if let limit, result > limit {
            return total
        }
        return result
    }

    /// Reads the buttons from the puzzle input.
    ///
    /// - Parameter input: The buttons, each in square brackets and separated by whitespace.
    /// - Returns: The buttons in the order they appear. Anything unrecognised is skipped.
    func parse(_ input: String) -> [Input] {
        input
            .split(whereSeparator: \.isWhitespace)
            .compactMap { token in
                Input(label: token.filter { $0 != "[" && $0 != "]" })
            }
    }
}
