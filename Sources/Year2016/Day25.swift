/// Day 25: Clock Signal.
///
/// The input is an assembunny program that outputs a signal using the `out` instruction. The task
/// is to find the lowest initial value of register `a` that makes it output `0, 1, 0, 1, ...`
/// forever. Forever cannot be tested, so each candidate runs until it has output a long enough
/// run of correctly alternating values (or breaks the pattern, which stops the computer early).
public struct Day25: Sendable {
    public init() {}

    /// How many correct, alternating outputs are accepted as "forever".
    private static let requiredOutputs = 100
    /// A cap on instructions run per candidate, so candidates that never output do not hang.
    private static let instructionLimit = 1_000_000

    /// The lowest starting value for register `a` that produces the alternating clock signal.
    public func part1(_ input: [String]) -> Int {
        let computer = BunnyComputer()
        let program = Day12.parse(input)

        for candidate in 0... {
            var expected = 0
            var outputs = 0

            // Returning false tells the computer to stop as soon as the pattern is broken (or complete).
            computer.connectOutput { value in
                guard value == expected else { return false }
                expected = 1 - expected
                outputs += 1
                return outputs < Day25.requiredOutputs
            }

            computer.reset(a: candidate)
            computer.execute(program: program, with: Day25.instructionLimit)

            if outputs >= Day25.requiredOutputs { return candidate }
        }

        return -1
    }
}
