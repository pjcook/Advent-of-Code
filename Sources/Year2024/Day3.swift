import StandardLibraries

/// Day 3: Mull It Over.
///
/// The corrupted memory contains valid `mul(X,Y)` instructions among garbage. Part 1 adds up the
/// products of all valid instructions. Part 2 also honours `do()` and `don't()`, which switch
/// multiplication on and off, starting enabled. The switch carries over between input lines.
///
/// This version scans the text by hand; `Day3WithRegEx` solves the same puzzle with regular
/// expressions.
public struct Day3 {
    public init() {}

    /// Part 1: the sum of every valid multiplication, ignoring `do()` and `don't()`.
    public func part1(_ input: [String]) -> Int {
        parse(input, isConditional: false).reduce(0) { $0 + $1.value1 * $1.value2 }
    }

    /// Part 2: the sum of the multiplications that are enabled by `do()` / `don't()`.
    public func part2(_ input: [String]) -> Int {
        parse(input, isConditional: true).reduce(0) { $0 + $1.value1 * $1.value2 }
    }
}

/// The same puzzle solved with regular expressions.
///
/// One expression matches `mul(X,Y)` with one to three digits per number. For part 2 the
/// expression also matches `do()` and `don't()`, so matches arrive in text order and the enabled
/// flag can be tracked as they are read.
public struct Day3WithRegEx {
    public init() {}

    let regex1 = try! RegularExpression(pattern: #"mul\((\d{1,3}),(\d{1,3})\)"#)
    let regex2 = try! RegularExpression(pattern: #"mul\((\d{1,3}),(\d{1,3})\)|(do)\(\)|(don)'t\(\)"#)

    /// Part 1: the sum of every valid multiplication.
    public func part1(_ input: [String]) throws -> Int {
        try calculate(input, regex: regex1)
    }

    /// Part 2: the sum of the multiplications that are enabled.
    public func part2(_ input: [String]) throws -> Int {
        try calculate(input, regex: regex2)
    }

    /// Adds up the products of the matches of `regex`.
    ///
    /// A match with a single capture group is a `do` or `don` instruction that toggles whether
    /// later multiplications count; a match with two groups is a multiplication.
    public func calculate(_ input: [String], regex: RegularExpression) throws -> Int {
        var result = 0
        var enabled = true

        for line in input {
            for match in regex.matches(in: line) {
                if match.captureGroups.count == 1 {
                    enabled = try match.string(at: 0) == "do"
                } else if enabled {
                    result += try match.integer(at: 0) * match.integer(at: 1)
                }
            }
        }

        return result
    }
}

extension Day3 {
    /// A single multiplication instruction.
    struct Instruction {
        let value1: Int
        let value2: Int
    }

    /// Whether `value` appears in `input` starting at character offset `i`.
    public func lookup(_ input: String, i: Int, value: String, inputLength: Int) -> Bool {
        guard i + value.count < inputLength else { return false }
        return input[i...i + value.count - 1] == value
    }

    /// Reads the enabled multiplications from the memory.
    ///
    /// The text is scanned one character at a time. At each position we try to match, in order,
    /// `mul(digits,digits)`, `do()` and `don't()`; anything else is skipped. When a `mul(` turns
    /// out to be malformed, scanning resumes at the very next character so that an overlapping
    /// valid instruction (such as `mul(3,mul(4,5)`) is not missed.
    func parse(_ lines: [String], isConditional: Bool) -> [Instruction] {
        var results = [Instruction]()
        var enabled = true

        for line in lines {
            let text = Array(line)
            var i = 0

            while i < text.count {
                if matches("mul(", in: text, at: i) {
                    if let (instruction, end) = multiplication(in: text, after: i + 4) {
                        if enabled { results.append(instruction) }
                        i = end
                        continue
                    }
                } else if isConditional, matches("do()", in: text, at: i) {
                    enabled = true
                    i += 4
                    continue
                } else if isConditional, matches("don't()", in: text, at: i) {
                    enabled = false
                    i += 7
                    continue
                }

                i += 1
            }
        }

        return results
    }

    /// Whether `literal` appears in `text` at `index`.
    private func matches(_ literal: String, in text: [Character], at index: Int) -> Bool {
        let characters = Array(literal)
        guard index + characters.count <= text.count else { return false }
        return text[index..<index + characters.count].elementsEqual(characters)
    }

    /// Reads `digits,digits)` starting at `start`, returning the instruction and the index just
    /// after the closing bracket, or `nil` if the text does not have that shape.
    private func multiplication(in text: [Character], after start: Int) -> (Instruction, Int)? {
        var index = start

        func number(endingWith terminator: Character) -> Int? {
            var digits = ""
            while index < text.count, text[index].isASCII, text[index].isNumber {
                digits.append(text[index])
                index += 1
            }
            guard index < text.count, text[index] == terminator, let value = Int(digits) else { return nil }
            index += 1
            return value
        }

        guard let value1 = number(endingWith: ","), let value2 = number(endingWith: ")") else { return nil }
        return (Instruction(value1: value1, value2: value2), index)
    }
}
