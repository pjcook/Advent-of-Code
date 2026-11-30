import StandardLibraries

/// Day 5: Supply Stacks.
///
/// The input starts with a drawing of crate stacks, then a blank line, then a list of
/// `move N from A to B` instructions. The answer is the crate on top of each stack after all
/// moves. Part 1's crane moves crates one at a time (reversing their order); part 2's moves them
/// all at once (keeping their order). The two parts share the same parsing and differ only in
/// the `Move` function they apply.
public struct Day5 {
    public init() {}

    /// The crates in one stack, bottom first.
    public typealias CrateStack = [Character]
    /// The stacks, keyed by their 1-based number.
    public typealias Stacks = [Int: CrateStack]
    /// A move instruction: the number of crates, the source stack and the destination stack.
    public typealias Instruction = (Int, Int, Int)
    /// A crane model: applies one instruction to the stacks.
    public typealias Move = ((inout Stacks, Instruction) -> Void)

    private static let instructionRegex = try! RegularExpression(
        pattern: #"[\w]* ([\d]+) [\w]* ([\d]+) [\w]* ([\d]+)"#
    )

    /// Part 1: the top crates when the crane moves one crate at a time.
    public func part1(_ input: [String]) throws -> String {
        try parse(input, move: move)
    }

    /// Part 2: the top crates when the crane moves several crates at once.
    public func part2(_ input: [String]) throws -> String {
        try parse(input, move: move9001)
    }

    /// The CrateMover 9000: crates are moved one by one, so a group arrives in reverse order.
    public func move(_ stacks: inout Stacks, _ instruction: Instruction) {
        let (count, source, destination) = instruction
        for _ in 0..<count {
            guard let crate = stacks[source]?.popLast() else { break }
            stacks[destination, default: []].append(crate)
        }
    }

    /// The CrateMover 9001: the whole group is lifted at once, so it keeps its order.
    public func move9001(_ stacks: inout Stacks, _ instruction: Instruction) {
        let (count, source, destination) = instruction
        let available = min(count, stacks[source]?.count ?? 0)
        guard available > 0, let group = stacks[source]?.suffix(available) else { return }
        stacks[source]?.removeLast(available)
        stacks[destination, default: []].append(contentsOf: group)
    }

    /// Builds the starting stacks, applies every instruction using `move`, and returns the top
    /// crate of each stack in stack order.
    ///
    /// In the drawing, the crate letter for stack `n` (counting from 0) sits at column `4n + 1`.
    /// The numbers line beneath the drawing tells us how many stacks there are, and the drawing
    /// is read from the bottom up so each crate can simply be appended.
    public func parse(_ lines: [String], move: Move) throws -> String {
        let blankIndex = lines.firstIndex(of: "") ?? lines.count
        guard blankIndex > 0 else { return "" }

        let numbersLine = blankIndex - 1
        let stackCount = lines[numbersLine].split(separator: " ").count

        var stacks = Stacks()
        for line in lines[..<numbersLine].reversed() {
            let characters = Array(line)
            for number in 1...max(stackCount, 1) {
                let column = 4 * (number - 1) + 1
                guard column < characters.count, characters[column] != " " else { continue }
                stacks[number, default: []].append(characters[column])
            }
        }

        for line in lines.dropFirst(blankIndex + 1) where !line.isEmpty {
            let match = try Self.instructionRegex.match(line)
            let instruction = try (match.integer(at: 0), match.integer(at: 1), match.integer(at: 2))
            move(&stacks, instruction)
        }

        return String(stacks.keys.sorted().compactMap { stacks[$0]?.last })
    }
}
