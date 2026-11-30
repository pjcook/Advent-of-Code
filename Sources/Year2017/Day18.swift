import StandardLibraries

/// Day 18: Duet.
///
/// A tiny assembly language with registers that start at zero. Its `snd` and `rcv` instructions
/// mean different things in each part of the puzzle, so the program is parsed once for each
/// meaning (see ``OpCode/Version``) and run on a small virtual machine.
///
/// Part 1 treats `snd` as playing a sound and `rcv` as recovering it. Part 2 treats them as sending
/// to and receiving from a second copy of the program, with the two copies running side by side.
public struct Day18 {
    public init() {}

    /// Part 1: the last sound played when a `rcv` instruction is first run on a non-zero register.
    public func part1(_ input: [String]) -> Int {
        var machine = Machine(operations: input.map { OpCode($0, version: .v1) })

        while let event = machine.step() {
            if case let .recovered(sound) = event {
                return sound
            }
        }

        return 0
    }

    /// Part 1 again. Retained for the existing tests, which exercise it separately from ``part1(_:)``.
    public func part1b(_ input: [String]) -> Int {
        part1(input)
    }

    /// Part 2: how many values program 1 sends before both programs are stuck or finished.
    ///
    /// The two programs run one at a time. Each runs for as long as it can, until it reaches a
    /// `rcv` with nothing waiting in its inbox (or runs off the end), and then the other gets a
    /// turn. Because the programs only interact through the message queues, the order they are
    /// scheduled in cannot change what they send. When a full round makes no progress for either
    /// program, they are deadlocked (or finished) and the count is complete.
    public func part2(_ input: [String]) -> Int {
        let operations = input.map { OpCode($0, version: .v2) }
        var machines = [
            Machine(operations: operations, registers: ["p": 0]),
            Machine(operations: operations, registers: ["p": 1])
        ]
        var inboxes = [Queue<Int>(), Queue<Int>()]
        var sentByProgram1 = 0
        var progressed = true

        while progressed {
            progressed = false

            for id in machines.indices {
                var isBlocked = false

                while !isBlocked, let event = machines[id].step() {
                    switch event {
                    case let .sent(value):
                        inboxes[1 - id].enqueue(value)
                        if id == 1 { sentByProgram1 += 1 }
                        progressed = true

                    case let .receiving(register):
                        if let value = inboxes[id].dequeue() {
                            machines[id].complete(receive: register, with: value)
                            progressed = true
                        } else {
                            isBlocked = true
                        }

                    case .recovered:
                        break
                    }
                }
            }
        }

        return sentByProgram1
    }

    /// Part 2 again. Retained for the existing tests, which exercise it separately from ``part2(_:)``.
    public func part2b(_ input: [String]) -> Int {
        part2(input)
    }
}

extension Day18 {
    /// A virtual machine that runs one program a single instruction at a time.
    ///
    /// Instructions that only affect the machine (arithmetic and jumps) are handled internally.
    /// Anything that involves the outside world is reported as an ``Event`` so the caller decides
    /// what it means.
    struct Machine {
        /// Something the program did that the caller needs to know about.
        enum Event {
            /// Version 1 `rcv` ran with a non-zero register. Carries the last sound played.
            case recovered(Int)
            /// Version 2 `snd` sent a value.
            case sent(Int)
            /// Version 2 `rcv` is waiting for a value for this register. The machine has not moved
            /// on; call ``Machine/complete(receive:with:)`` once a value is available.
            case receiving(Register)
        }

        let operations: [OpCode]
        var registers: Registers
        var index = 0
        var lastSound = 0

        init(operations: [OpCode], registers: Registers = [:]) {
            self.operations = operations
            self.registers = registers
        }

        /// Runs instructions until one produces an event.
        ///
        /// - Returns: The event that occurred, or `nil` once the program has run off its end. A
        ///   `nil` result is only returned when the machine has terminated, so the caller can
        ///   loop with `while let event = machine.step()`.
        mutating func step() -> Event? {
            while operations.indices.contains(index) {
                if let event = execute(operations[index]) {
                    return event
                }
            }
            return nil
        }

        /// Stores `value` in `register`, then moves on past the `rcv` that was waiting for it.
        mutating func complete(receive register: Register, with value: Int) {
            registers[register] = value
            index += 1
        }

        /// Runs a single instruction, returning an event if it needs the caller's attention.
        private mutating func execute(_ operation: OpCode) -> Event? {
            switch operation {
            case let .play(value):
                lastSound = value.value(with: registers)

            case let .send(value):
                index += 1
                return .sent(value.value(with: registers))

            case let .recover(register):
                if registers[register, default: 0] != 0 {
                    index += 1
                    return .recovered(lastSound)
                }

            case let .receive(register):
                return .receiving(register)

            case let .set(register, value):
                registers[register] = value.value(with: registers)

            case let .add(register, value):
                registers[register, default: 0] += value.value(with: registers)

            case let .multiply(register, value):
                registers[register, default: 0] *= value.value(with: registers)

            case let .mod(register, value):
                registers[register, default: 0] %= value.value(with: registers)

            case let .jump(condition, offset):
                if condition.value(with: registers) > 0 {
                    index += offset.value(with: registers)
                    return nil
                }
            }

            index += 1
            return nil
        }
    }
}
