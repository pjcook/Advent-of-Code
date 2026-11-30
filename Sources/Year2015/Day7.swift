import StandardLibraries

/// Day 7: Some Assembly Required.
///
/// A circuit of wires and 16-bit logic gates is described one connection per line, such as
/// `x AND y -> d`. A wire's signal is only known once every wire feeding it is known, so the
/// puzzle is solved by recursively resolving a wire's inputs and caching each result.
public struct Day7 {
    public init() {}

    /// A wire's name, such as `a`. Operands in the input may also be literal numbers.
    public typealias ID = String

    /// The gate or source driving a wire. Operands are `ID`s because they may name another wire
    /// or hold a number; `resolve` tells the two apart.
    public enum Command {
        case literal(Int)
        case passthrough(ID)
        case lshift(ID, Int)
        case rshift(ID, Int)
        case and(ID, ID)
        case or(ID, ID)
        case not(ID)
    }

    /// One line of the circuit: the wire `id` and the `command` that drives it.
    ///
    /// This is a class so a resolved signal can be cached in `outputValue`. Without the cache, a
    /// wire shared by many gates would be recomputed exponentially many times.
    public class Instruction {
        public let id: ID
        public var outputValue: Int?
        public let command: Command

        public init(id: ID, outputValue: Int?, command: Command) {
            self.id = id
            self.outputValue = outputValue
            self.command = command
        }
    }

    /// Part 1: what signal is ultimately provided to wire `calculate`?
    public func part1(_ input: [String], calculate: ID) throws -> Int {
        let instructions = try parse(input)
        guard let instruction = instructions[calculate] else { return 0 }
        return resolve(instruction, instructions: instructions)
    }

    /// Works out the signal on a wire, resolving (and caching) every wire it depends on first.
    ///
    /// All values are 16-bit, so `NOT` flips the lower 16 bits only.
    public func resolve(_ instruction: Instruction, instructions: [ID: Instruction]) -> Int {
        if let value = instruction.outputValue {
            return value
        }

        /// An operand is either a number or the name of another wire.
        func value(of operand: ID) -> Int {
            Int(operand) ?? resolve(instructions[operand]!, instructions: instructions)
        }

        let result: Int
        switch instruction.command {
        case let .literal(value): result = value
        case let .passthrough(id): result = value(of: id)
        case let .lshift(id, amount): result = value(of: id) << amount
        case let .rshift(id, amount): result = value(of: id) >> amount
        case let .and(lhs, rhs): result = value(of: lhs) & value(of: rhs)
        case let .or(lhs, rhs): result = value(of: lhs) | value(of: rhs)
        case let .not(id): result = ~value(of: id) & 0xFFFF
        }

        instruction.outputValue = result
        return result
    }

    /// Builds the circuit, keyed by the wire each line drives.
    ///
    /// Each line is `<gate> -> <wire>`. The gate side has one token (a number or a wire),
    /// two (`NOT x`) or three (`x AND y`, `x LSHIFT 2`, and so on).
    ///
    /// - Throws: If a line isn't in a recognised format.
    public func parse(_ input: [String]) throws -> [ID: Instruction] {
        var instructions = [ID: Instruction]()

        for line in input where !line.isEmpty {
            let sides = line.components(separatedBy: " -> ")
            guard sides.count == 2 else { throw RegularExpression.NoMatch(input: line) }

            let id = sides[1]
            let tokens = sides[0].split(separator: " ").map(String.init)
            let command: Command

            switch tokens.count {
            case 1:
                command = Int(tokens[0]).map(Command.literal) ?? .passthrough(tokens[0])
            case 2 where tokens[0] == "NOT":
                command = .not(tokens[1])
            case 3:
                switch (tokens[1], Int(tokens[2])) {
                case ("LSHIFT", let amount?): command = .lshift(tokens[0], amount)
                case ("RSHIFT", let amount?): command = .rshift(tokens[0], amount)
                case ("AND", _): command = .and(tokens[0], tokens[2])
                case ("OR", _): command = .or(tokens[0], tokens[2])
                default: throw RegularExpression.NoMatch(input: line)
                }
            default:
                throw RegularExpression.NoMatch(input: line)
            }

            var cachedValue: Int?
            if case let .literal(value) = command { cachedValue = value }
            instructions[id] = Instruction(id: id, outputValue: cachedValue, command: command)
        }

        return instructions
    }
}
