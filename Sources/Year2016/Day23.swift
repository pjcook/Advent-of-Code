/// Day 23: Safe Cracking.
///
/// The input is an assembunny program (see ``BunnyComputer``) extended with the `tgl` instruction,
/// which rewrites other instructions as it runs. The program computes a factorial plus a constant;
/// the computer recognises its multiply loops and runs them in a single step, so even the
/// 12-egg version finishes quickly.
public struct Day23 {
    public init() {}

    /// Runs the program with register `a` set to `a` (the number of eggs) and returns the final
    /// value in register `a`. Part 1 uses 7 eggs and part 2 uses 12.
    public func part1(_ input: [String], a: Int = 0) -> Int {
        let computer = BunnyComputer(a: a)
        computer.execute(program: Day12.parse(input))
        return computer.a
    }
}
