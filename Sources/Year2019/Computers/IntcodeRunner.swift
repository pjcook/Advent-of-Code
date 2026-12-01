import StandardLibraries

/// Runs an Intcode program from start to finish with a prepared list of inputs.
///
/// Many puzzles only need "give the program these numbers, then collect everything it prints".
/// This wraps `Computer` and its delegate callbacks so those days do not each need their own
/// delegate. Puzzles that must react to each output while the program runs (for example the
/// droid, painting robot and network days) implement `ComputerDelegate` themselves instead.
final class IntcodeRunner: ComputerDelegate {
    private let program: [Int]
    private let forceWriteMode: Bool
    private var inputs = [Int]()
    private var nextInput = 0
    private var fallbackInput = 0
    private var outputs = [Int]()
    private var finished = false

    /// - Parameters:
    ///   - program: The Intcode program.
    ///   - forceWriteMode: Whether write parameters ignore their mode, as in the early puzzles
    ///     that predate relative mode.
    init(program: [Int], forceWriteMode: Bool = false) {
        self.program = program
        self.forceWriteMode = forceWriteMode
    }

    /// Runs the program until it halts and returns every value it output, in order.
    ///
    /// - Parameters:
    ///   - inputs: The values supplied, in order, each time the program asks for input.
    ///   - fallbackInput: What the program receives once `inputs` has run out. Programs that never
    ///     ask for more than they were given are unaffected; others see this value every time.
    func run(inputs: [Int] = [], fallbackInput: Int = -1) -> [Int] {
        self.inputs = inputs
        self.fallbackInput = fallbackInput
        nextInput = 0
        outputs = []
        finished = false

        let computer = Computer(forceWriteMode: forceWriteMode)
        computer.delegate = self
        computer.loadProgram(program)

        // The computer only holds its delegate weakly, so make sure this runner outlives the loop.
        withExtendedLifetime(self) {
            while !finished {
                computer.tick()
            }
        }

        return outputs
    }

    func readInput(id: Int) -> Int {
        guard nextInput < inputs.count else { return fallbackInput }
        defer { nextInput += 1 }
        return inputs[nextInput]
    }

    func computerFinished(id: Int) {
        finished = true
    }

    func processOutput(id: Int, value: Int) {
        outputs.append(value)
    }
}
