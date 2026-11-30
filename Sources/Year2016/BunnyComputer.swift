import StandardLibraries

/// The "assembunny" computer used by days 12, 23 and 25.
///
/// It has four integer registers (`a` to `d`) and a handful of instructions: `cpy`, `inc`, `dec`,
/// `jnz`, plus `tgl` (day 23) and `out` (day 25). A program is run until the instruction pointer
/// moves past its end, or until an `out` consumer asks the computer to stop.
///
/// The puzzle programs spend nearly all their time in tiny counting loops that just add or
/// multiply, so ``execute(program:)`` recognises those loops and performs them in one step.
public final class BunnyComputer {
    public var a: Int
    public var b: Int
    public var c: Int
    public var d: Int
    private var instructionPointer: Int = 0
    private var program: [BunnyComputerInstruction] = []
    private var outputTo: ((Int) -> Bool)?
    private var shouldTerminate = false

    public init(a: Int = 0, b: Int = 0, c: Int = 0, d: Int = 0) {
        self.a = a
        self.b = b
        self.c = c
        self.d = d
    }

    /// Sets the registers and rewinds to the first instruction so the computer can run again.
    public func reset(a: Int = 0, b: Int = 0, c: Int = 0, d: Int = 0) {
        self.a = a
        self.b = b
        self.c = c
        self.d = d
        instructionPointer = 0
        shouldTerminate = false
    }

    /// Sends every `out` value to `to`. Returning `false` from it stops the computer.
    public func connectOutput(to: ((Int) -> Bool)?) {
        outputTo = to
    }

    /// Runs `input` to completion, using loop shortcuts to skip repeated adding and multiplying.
    public func execute(program input: [BunnyComputerInstruction]) {
        program = input

        while !shouldTerminate, instructionPointer < program.count {
            if multiplyLoopShortcut() || addLoopShortcut() { continue }
            process(instruction: program[instructionPointer])
        }
    }

    /// Runs `input` for at most `limit` instructions, without loop shortcuts so that `out`
    /// instructions inside loops are still seen one by one.
    public func execute(program input: [BunnyComputerInstruction], with limit: Int) {
        program = input

        var count = 0
        while !shouldTerminate, instructionPointer < program.count, count < limit {
            process(instruction: program[instructionPointer])
            count += 1
        }
    }

    /// Recognises the `inc x; dec y; jnz y -2` loop, which adds `y` to `x`, and performs it in a
    /// single step. The program is checked on every call as `tgl` can rewrite it while running.
    private func addLoopShortcut() -> Bool {
        guard instructionPointer + 2 < program.count,
              case let .increase(.register(x)) = program[instructionPointer],
              case let .decrease(.register(y)) = program[instructionPointer + 1],
              case let .jump(.register(counter), .value(-2)) = program[instructionPointer + 2],
              y == counter, x != y else { return false }

        let amount = self[y]
        guard amount > 0 else { return false }
        self[x] += amount
        self[y] = 0
        instructionPointer += 3
        return true
    }

    /// Recognises `cpy s c; inc x; dec c; jnz c -2; dec d; jnz d -5`, which adds `s * d` to `x`,
    /// and performs it in a single step.
    private func multiplyLoopShortcut() -> Bool {
        guard instructionPointer + 5 < program.count,
              case let .copy(source, .register(c)) = program[instructionPointer],
              case let .increase(.register(x)) = program[instructionPointer + 1],
              case let .decrease(.register(c2)) = program[instructionPointer + 2],
              case let .jump(.register(counter), .value(-2)) = program[instructionPointer + 3],
              case let .decrease(.register(d)) = program[instructionPointer + 4],
              case let .jump(.register(outerCounter), .value(-5)) = program[instructionPointer + 5],
              c == c2, c == counter, d == outerCounter,
              Set([c, x, d]).count == 3 else { return false }

        if case let .register(register) = source, register == c || register == d { return false }
        let factor = resolve(source)
        let count = self[d]
        guard factor > 0, count > 0 else { return false }
        self[x] += factor * count
        self[c] = 0
        self[d] = 0
        instructionPointer += 6
        return true
    }

    /// Reads or writes a register by name.
    private subscript(register: BunnyComputerRegister) -> Int {
        get {
            switch register {
            case .a: a
            case .b: b
            case .c: c
            case .d: d
            }
        }
        set {
            switch register {
            case .a: a = newValue
            case .b: b = newValue
            case .c: c = newValue
            case .d: d = newValue
            }
        }
    }

    /// The number an operand stands for: a literal, or the current value of a register.
    private func resolve(_ operand: BunnyComputerInstructionValue) -> Int {
        switch operand {
        case let .value(value): value
        case let .register(register): self[register]
        }
    }

    /// Executes one instruction and moves the instruction pointer on.
    public func process(instruction: BunnyComputerInstruction) {
        switch instruction {
        case let .copy(source, .register(destination)):
            // cpy x y copies x (an integer or a register's value) into register y.
            self[destination] = resolve(source)

        case .copy(_, .value):
            // Toggling can leave a copy with a number as its target, which does nothing.
            break

        case let .increase(.register(register)):
            self[register] += 1

        case let .decrease(.register(register)):
            self[register] -= 1

        case .increase(.value), .decrease(.value):
            break

        case let .jump(condition, offset):
            // jnz x y jumps y instructions away (negative is backwards), but only if x is not zero.
            if resolve(condition) != 0 {
                instructionPointer += resolve(offset)
                return
            }

        case let .toggle(offset):
            // tgl x changes the instruction x away, so programs can rewrite themselves.
            let target = instructionPointer + resolve(offset)
            if program.indices.contains(target) {
                program[target] = program[target].toggled
            }

        case let .output(value):
            if let outputTo, !outputTo(resolve(value)) {
                shouldTerminate = true
            }
        }

        instructionPointer += 1
    }
}

public enum BunnyComputerRegister: String {
    case a, b, c, d
}

/// An operand: either a literal number or a register.
public enum BunnyComputerInstructionValue {
    case value(Int)
    case register(BunnyComputerRegister)

    public init?(rawValue: String) {
        if let value = Int(rawValue) {
            self = .value(value)
        } else if let register = BunnyComputerRegister(rawValue: rawValue) {
            self = .register(register)
        } else {
            return nil
        }
    }
}

public enum BunnyComputerInstruction {
    case copy(BunnyComputerInstructionValue, BunnyComputerInstructionValue)
    case increase(BunnyComputerInstructionValue)
    case decrease(BunnyComputerInstructionValue)
    case jump(BunnyComputerInstructionValue, BunnyComputerInstructionValue)
    case toggle(BunnyComputerInstructionValue)
    case output(BunnyComputerInstructionValue)

    /// Parses an instruction that is known to be valid. Traps on malformed input; use
    /// ``init(rawValue:)`` to handle bad input.
    public init(_ value: String) {
        guard let instruction = BunnyComputerInstruction(rawValue: value) else {
            preconditionFailure("Invalid instruction: \(value)")
        }
        self = instruction
    }

    /// Parses lines such as `cpy 41 a` or `jnz c -2`, returning `nil` if they are malformed.
    public init?(rawValue: String) {
        let parts = rawValue.split(separator: " ").map(String.init)
        guard let name = parts.first else { return nil }
        let operands = parts.dropFirst().compactMap(BunnyComputerInstructionValue.init(rawValue:))
        guard operands.count == parts.count - 1 else { return nil }

        switch (name, operands.count) {
        case ("cpy", 2): self = .copy(operands[0], operands[1])
        case ("inc", 1): self = .increase(operands[0])
        case ("dec", 1): self = .decrease(operands[0])
        case ("jnz", 2): self = .jump(operands[0], operands[1])
        case ("tgl", 1): self = .toggle(operands[0])
        case ("out", 1): self = .output(operands[0])
        default: return nil
        }
    }

    /// The instruction `tgl` turns this one into: one-argument instructions become `inc` (or
    /// `dec` for `inc`), two-argument ones become `jnz` (or `cpy` for `jnz`). `out` is unaffected.
    fileprivate var toggled: BunnyComputerInstruction {
        switch self {
        case let .increase(value): .decrease(value)
        case let .decrease(value), let .toggle(value): .increase(value)
        case let .copy(x, y): .jump(x, y)
        case let .jump(x, y): .copy(x, y)
        case .output: self
        }
    }
}
