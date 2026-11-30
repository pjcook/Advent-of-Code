/// Day 9: Sensor Boost.
///
/// Completes the Intcode computer with relative-mode parameters, a relative base register and
/// memory far larger than the program (the `Computer` stores registers sparsely in a dictionary,
/// so any address can be read or written). The BOOST program is run in test mode or sensor mode.
public struct Day9 {
    public init() {}

    /// Runs BOOST with `code` as its input and returns its last output.
    ///
    /// Input 1 runs the self-test, which outputs only the BOOST keycode if every opcode is
    /// implemented correctly (part 1). Input 2 runs sensor boost mode and outputs the coordinates
    /// of the distress signal (part 2).
    public func part1(_ input: [Int], code: Int) -> Int {
        IntcodeRunner(program: input)
            .run(fallbackInput: code)
            .last ?? -1
    }
}
