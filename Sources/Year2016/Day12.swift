/// Day 12: Leonardo's Monorail.
///
/// The input is a program for the assembunny computer (see ``BunnyComputer``) that computes a
/// Fibonacci-style number into register `a`. Running it is all that is needed; the computer's loop
/// shortcuts keep the run fast.
public struct Day12 {
    public init() {}

    /// Part 1: the value in register `a` once the program finishes.
    public func part1(_ input: [String]) -> Int {
        run(input, computer: BunnyComputer())
    }

    /// Part 2: the same, but with register `c` starting at 1 (so the program does extra work).
    public func part2(_ input: [String]) -> Int {
        run(input, computer: BunnyComputer(c: 1))
    }

    private func run(_ input: [String], computer: BunnyComputer) -> Int {
        computer.execute(program: Day12.parse(input))
        return computer.a
    }
}

extension Day12 {
    static func parse(_ input: [String]) -> [BunnyComputerInstruction] {
        input.map(BunnyComputerInstruction.init)
    }
}
