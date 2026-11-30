import StandardLibraries

/// Day 7: Amplification Circuit.
///
/// Five amplifiers, each running the same Intcode program, are wired in a chain: the output of
/// each is the input of the next. Every amplifier first reads its phase setting, then its input
/// signal. The puzzle asks for the phase-setting ordering that produces the biggest signal from
/// the last amplifier.
///
/// There are only 5! = 120 orderings, so each is simulated and the best kept. The computers
/// talk through the `ComputerDelegate` callbacks: an output is queued as the next amplifier's
/// input, and the simulation switches to that amplifier.
public final class Day7 {
    public init() {}

    private static let amplifierCount = 5

    /// Values waiting to be read, keyed by the id of the amplifier that will read them.
    private var inputs = [Int: [Int]]()
    /// The most recent value any amplifier has output.
    private var output = 0
    /// Set once the last amplifier halts.
    private var finished = false
    /// The amplifier currently being run.
    private var currentAmplifier = 0

    /// Part 1: the highest thruster signal when the amplifiers are chained once, A to E.
    ///
    /// Each amplifier runs to completion from the signal handed on by the previous one, with
    /// phase settings `0...4` in some order.
    public func part1(_ input: [Int], settings: [Int]) -> Int {
        maximumSignal(input, settings: settings)
    }

    /// Part 2: the highest thruster signal in feedback-loop mode.
    ///
    /// The last amplifier's output is fed back to the first, and the amplifiers keep passing
    /// signals round until the last one halts. The final output of the last amplifier is the
    /// result. Phase settings are `5...9` in some order.
    ///
    /// The same simulation serves both parts: with a single pass the first amplifier simply halts
    /// when control returns to it, so it never needs a second input.
    public func part2(_ input: [Int], settings: [Int]) -> Int {
        maximumSignal(input, settings: settings)
    }

    /// Tries every ordering of `settings` and returns the largest signal the last amplifier makes.
    private func maximumSignal(_ program: [Int], settings: [Int]) -> Int {
        let computers = (0..<Self.amplifierCount).map { id in
            let computer = Computer(id: id, forceWriteMode: true)
            computer.delegate = self
            return computer
        }

        var best = 0
        settings.forEachOrdering { ordering in
            for computer in computers {
                computer.loadProgram(program)
                computer.reset()
            }
            best = max(best, simulate(computers, phaseSettings: ordering))
        }
        return best
    }

    /// Runs the amplifier circuit with one phase setting per amplifier and returns the last output.
    ///
    /// Every amplifier is given its phase setting, and the first also gets the initial signal `0`.
    /// Then the circuit runs one amplifier at a time: `processOutput` moves `currentAmplifier` on
    /// whenever one produces a signal, so the loop hands over control at exactly the right moments.
    /// An amplifier that has halted is skipped, and the loop ends when the last one halts.
    private func simulate(_ computers: [Computer], phaseSettings: [Int]) -> Int {
        inputs = [:]
        output = 0
        currentAmplifier = 0
        finished = false

        for (id, setting) in phaseSettings.enumerated() {
            inputs[id] = [setting]
        }
        inputs[0, default: []].append(0)

        while !finished {
            while !computers[currentAmplifier].isFinished {
                computers[currentAmplifier].tick()
            }
            currentAmplifier = (currentAmplifier + 1) % Self.amplifierCount
        }

        return output
    }
}

extension Day7: ComputerDelegate {
    /// Passes the output on as the next amplifier's input and switches control to it.
    public func processOutput(id: Int, value: Int) {
        output = value
        let next = (id + 1) % Self.amplifierCount
        inputs[next, default: []].append(value)
        currentAmplifier = next
    }

    /// Supplies the next queued value for amplifier `id`, or `-1` if nothing is waiting.
    public func readInput(id: Int) -> Int {
        guard inputs[id, default: []].isEmpty == false else { return -1 }
        return inputs[id, default: []].removeFirst()
    }

    public func computerFinished(id: Int) {
        if id == Self.amplifierCount - 1 {
            finished = true
        }
    }
}
