/// Day 5: Sunny with a Chance of Asteroids.
///
/// Extends the Intcode computer with input, output, parameter modes (position or immediate) and
/// jump/comparison instructions. The program is a diagnostic: it reads one "system ID" and prints
/// a series of self-test results followed by the diagnostic code.
public struct Day5 {
    public init() {}

    /// Runs the diagnostic with the given system ID and returns its final output.
    ///
    /// A correctly working computer outputs zeros for every self-test, so the last output is the
    /// diagnostic code. System ID 1 tests the air conditioner (part 1) and 5 the thermal radiators
    /// (part 2). The program asks for its single input once, but the ID is supplied every time it
    /// asks, which is all the puzzle needs.
    public func part1(_ input: [Int], code: Int = 1) -> Int {
        IntcodeRunner(program: input, forceWriteMode: true)
            .run(fallbackInput: code)
            .last ?? -1
    }
}
