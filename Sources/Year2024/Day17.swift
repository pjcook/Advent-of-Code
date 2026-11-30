import StandardLibraries

/// Day 17: Chronospatial Computer.
///
/// A tiny 3-bit computer with registers A, B and C runs a program and prints its output. Part 1
/// runs the program as given and reports the output. Part 2 asks for the lowest initial value of
/// register A that makes the program output a copy of itself.
///
/// Brute force is hopeless, but these programs consume register A three bits per loop (A is
/// shifted right by 3 each time round) and each output digit depends only on the bits of A that
/// remain. So A can be built from the most significant end: for the last output digit only the top
/// three bits matter, then each further digit adds three more bits below. At every step we try all
/// eight values of the next three bits and keep the ones that reproduce the matching tail of the
/// program.
public struct Day17 {
    public init() {}

    /// Part 1: the program's output, comma separated.
    public func part1(_ computer: Computer) -> String {
        computer.run().map(String.init).joined(separator: ",")
    }

    /// Part 2: the lowest value for register A that makes the program output itself.
    ///
    /// `candidates` holds every value of A that reproduces the last `n` program digits. Extending
    /// one by three more bits gives `a * 8 + bits`, which is kept if the program, run from it,
    /// outputs the last `n + 1` digits. Several candidates may survive at each level, because
    /// different lower bits can still give the same digit, so all of them are carried forward.
    public func part2(_ computer: Computer) -> Int {
        let program = computer.program
        var candidates = [0]

        for length in 1...program.count {
            let target = Array(program.suffix(length))
            candidates = candidates.flatMap { candidate in
                (0..<8).map { candidate * 8 + $0 }.filter { value in
                    Computer(a: value, b: 0, c: 0, program: program).run() == target
                }
            }
        }

        return candidates.min() ?? -1
    }
}

extension Day17 {
    /// The 3-bit computer: three registers, a program and an instruction pointer.
    public final class Computer {
        public var a: Int
        public var b: Int
        public var c: Int

        public let program: [Int]
        public var pointer = 0

        public init(a: Int, b: Int, c: Int, program: [Int]) {
            self.program = program
            self.a = a
            self.b = b
            self.c = c
        }

        /// Runs the program until the instruction pointer moves past its end, returning every
        /// value output on the way.
        ///
        /// Instructions come in (opcode, operand) pairs. A "combo" operand is a literal for 0...3
        /// and register A, B or C for 4...6. Dividing by `2^n` is the same as shifting right `n` bits.
        public func run() -> [Int] {
            var output = [Int]()

            func combo(_ operand: Operand) -> Int {
                switch operand {
                case 4: a
                case 5: b
                case 6: c
                default: operand
                }
            }

            while pointer + 1 < program.count, let opcode = Opcode(rawValue: program[pointer]) {
                let operand = program[pointer + 1]

                switch opcode {
                case .adv: a >>= combo(operand)
                case .bxl: b ^= operand
                case .bst: b = combo(operand) % 8
                case .jnz:
                    if a != 0 {
                        pointer = operand
                        continue
                    }
                case .bxc: b ^= c
                case .out: output.append(combo(operand) % 8)
                case .bdv: b = a >> combo(operand)
                case .cdv: c = a >> combo(operand)
                }

                pointer += 2
            }

            return output
        }
    }

    /// The eight instructions, numbered by opcode.
    ///
    /// - `adv`, `bdv`, `cdv`: divide A by 2 to the combo operand, into A, B or C.
    /// - `bxl`: B xor the literal operand.
    /// - `bst`: B = combo operand modulo 8.
    /// - `jnz`: jump to the literal operand if A is not zero.
    /// - `bxc`: B xor C.
    /// - `out`: output the combo operand modulo 8.
    enum Opcode: Int {
        case adv = 0
        case bxl = 1
        case bst = 2
        case jnz = 3
        case bxc = 4
        case out = 5
        case bdv = 6
        case cdv = 7
    }

    typealias Operand = Int
}
