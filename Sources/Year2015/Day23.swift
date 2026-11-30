import StandardLibraries

/// Day 23: Opening the Turing Lock.
///
/// The lock is a tiny computer with two registers, `a` and `b`, and six instructions. Part 1 runs
/// the program from the input and reports the final value of `b`; part 2 does the same with `a`
/// starting at 1. The solution is a straightforward interpreter.
public struct Day23 {
    public init() {}

    /// Part 1: the value in register `b` when the program finishes, starting with both registers at 0.
    public func part1(_ input: [String]) -> Int {
        run(input, a: 0)
    }

    /// Part 2: the value in register `b` when the program finishes, starting with `a = 1`.
    public func part2(_ input: [String]) -> Int {
        run(input, a: 1)
    }

    private func run(_ input: [String], a: Int) -> Int {
        let computer = Computer(instructions: input.map(OpCode.init), a: a)
        computer.execute()
        return computer.b
    }

    enum Register: String {
        case a, b
    }

    typealias Value = Int

    /// The six instructions. Jump offsets are relative to the jump instruction itself.
    ///
    /// - `hlf r` halves register `r`.
    /// - `tpl r` triples register `r`.
    /// - `inc r` adds one to register `r`.
    /// - `jmp offset` always jumps.
    /// - `jie r, offset` jumps if `r` is even.
    /// - `jio r, offset` jumps if `r` is exactly 1 ("jump if one", not "if odd").
    enum OpCode {
        case half(Register)
        case triple(Register)
        case increment(Register)
        case jump(Value)
        case jumpIfEven(Register, Value)
        case jumpIfOne(Register, Value)

        /// Parses a line such as `jio a, +2`. Traps on an unknown instruction, since a malformed
        /// program is not something to recover from.
        init(_ input: String) {
            let parts = input.replacing(",", with: "").split(separator: " ").map(String.init)
            switch parts[0] {
            case "hlf": self = .half(Register(rawValue: parts[1])!)
            case "tpl": self = .triple(Register(rawValue: parts[1])!)
            case "inc": self = .increment(Register(rawValue: parts[1])!)
            case "jmp": self = .jump(Value(parts[1])!)
            case "jie": self = .jumpIfEven(Register(rawValue: parts[1])!, Value(parts[2])!)
            case "jio": self = .jumpIfOne(Register(rawValue: parts[1])!, Value(parts[2])!)
            default: fatalError("Unknown opcode \(parts[0])")
            }
        }
    }

    /// The machine: two registers and a pointer to the next instruction.
    final class Computer {
        var instructions: [OpCode]
        var a: Int
        var b: Int
        var pointer = 0

        init(instructions: [OpCode], a: Int = 0, b: Int = 0) {
            self.instructions = instructions
            self.a = a
            self.b = b
        }

        subscript(register: Register) -> Int {
            get { register == .a ? a : b }
            set {
                if register == .a { a = newValue } else { b = newValue }
            }
        }

        /// Runs until the pointer moves outside the program.
        func execute() {
            while instructions.indices.contains(pointer) {
                process(instruction: instructions[pointer])
            }
        }

        /// Carries out one instruction and moves the pointer: by one, or by the jump offset.
        func process(instruction: OpCode) {
            var offset = 1

            switch instruction {
            case let .half(register): self[register] /= 2
            case let .triple(register): self[register] *= 3
            case let .increment(register): self[register] += 1
            case let .jump(value): offset = value
            case let .jumpIfEven(register, value): if self[register].isEven { offset = value }
            case let .jumpIfOne(register, value): if self[register] == 1 { offset = value }
            }

            pointer += offset
        }
    }
}
