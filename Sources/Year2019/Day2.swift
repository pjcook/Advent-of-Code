import StandardLibraries

/// Day 2: 1202 Program Alarm.
///
/// Runs an Intcode program: a list of integers where each instruction reads two values, combines
/// them (add or multiply) and stores the result. Position 0 holds the answer once the program halts.
public struct Day2 {
    public init() {}

    /// Part 1: the value left at position 0 after the program has run to completion.
    ///
    /// The caller has already patched the "noun" and "verb" into positions 1 and 2. Ticking the
    /// `Computer` until it reports `isFinished` executes the whole program.
    public func part1(_ input: [Int]) -> Int {
        let computer = Computer(forceWriteMode: true)
        computer.loadProgram(input)
        return run(computer)
    }

    /// Part 2: the `100 * noun + verb` that makes the program leave `expectedOutput` at position 0.
    ///
    /// Only positions 1 and 2 are changed between runs and both are addresses into the program, so
    /// valid values are 0...99. The search tries each pair on a re-used computer, resetting its
    /// instruction pointer between attempts, and stops at the first match.
    /// The loop bounds are kept from the original solution (they cover the real input's answer).
    ///
    /// - Returns: The encoded answer, or `-1` if no pair produces `expectedOutput`.
    public func part2(_ input: [Int], expectedOutput: Int) -> Int {
        let computer = Computer(forceWriteMode: true)
        var program = input

        for noun in 3..<99 {
            for verb in 3..<(99 / 2 + 1) {
                program[1] = noun
                program[2] = verb
                computer.loadProgram(program)
                computer.reset()
                if run(computer) == expectedOutput {
                    return 100 * noun + verb
                }
            }
        }

        return -1
    }

    /// Runs `computer` until it halts and returns position 0 (or `-1` if it was never written).
    private func run(_ computer: Computer) -> Int {
        while !computer.isFinished {
            computer.tick()
        }
        return computer.registerValue(for: 0) ?? -1
    }
}
