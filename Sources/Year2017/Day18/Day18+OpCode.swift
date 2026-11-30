extension Day18 {
    public typealias Registers = [Register: Value]
    public typealias Register = Character
    public typealias Value = Int

    /// An instruction operand, which is either a number or the name of a register to read.
    public struct OpCodeValue {
        private let storage: String

        public init(_ input: String) {
            self.storage = input
        }

        /// The operand's value: the number itself, or the current contents of the register.
        public func value(with registers: Registers) -> Int {
            if let value = Int(storage) { return value }
            guard let register = storage.first else { return 0 }
            return registers[register, default: 0]
        }

        /// The operand exactly as it was written in the input.
        public var privateStorage: String { storage }
    }

    /// One parsed instruction.
    ///
    /// `snd` and `rcv` mean different things in each part of the puzzle, so they are parsed into
    /// the part 1 cases (`play`, `recover`) or the part 2 cases (`send`, `receive`) depending on
    /// the requested ``Version``.
    public enum OpCode {
        public enum Version {
            case v1, v2
        }

        /// `snd X` in version 1: play a sound.
        case play(OpCodeValue)
        /// `snd X` in version 2: send a value to the other program.
        case send(OpCodeValue)
        /// `rcv X` in version 1: recover the last sound if `X` is not zero.
        case recover(Register)
        /// `rcv X` in version 2: wait for a value from the other program and store it in `X`.
        case receive(Register)
        case set(Register, OpCodeValue)
        case add(Register, OpCodeValue)
        case multiply(Register, OpCodeValue)
        case mod(Register, OpCodeValue)
        /// `jgz X Y`: jump by `Y` if `X` is greater than zero.
        case jump(OpCodeValue, OpCodeValue)

        /// Parses a line such as `set a 1`. An unrecognised instruction is a programming error
        /// in the puzzle input, so it stops the program.
        public init(_ value: String, version: Version) {
            let parts = value.split(separator: " ").map(String.init)
            guard parts.count >= 2, let register = parts[1].first else {
                fatalError("Malformed instruction: \(value)")
            }
            let operand = OpCodeValue(parts[1])
            let second = OpCodeValue(parts.count > 2 ? parts[2] : "0")

            switch parts[0] {
            case "snd": self = version == .v1 ? .play(operand) : .send(operand)
            case "rcv": self = version == .v1 ? .recover(register) : .receive(register)
            case "set": self = .set(register, second)
            case "add": self = .add(register, second)
            case "mul": self = .multiply(register, second)
            case "mod": self = .mod(register, second)
            case "jgz": self = .jump(operand, second)
            default: fatalError("Unknown opcode \(parts[0])")
            }
        }
    }
}
