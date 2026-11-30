import StandardLibraries

/// Day 10: Elves Look, Elves Say.
///
/// "Look-and-say" reads a digit sequence aloud: `111221` is "three 1s, two 2s, one 1" and
/// becomes `312211`. The puzzle applies this repeatedly and asks for the resulting length.
public struct Day10 {
    public init() {}

    /// Part 1: the length of the sequence after 40 rounds.
    public func part1(_ input: [Int]) -> Int {
        lengthAfter(rounds: 40, of: input)
    }

    /// Part 2: the length of the sequence after 50 rounds.
    public func part2(_ input: [Int]) -> Int {
        lengthAfter(rounds: 50, of: input)
    }

    private func lengthAfter(rounds: Int, of input: [Int]) -> Int {
        (0..<rounds).reduce(input) { sequence, _ in process(sequence) }.count
    }

    /// Applies one round of look-and-say.
    ///
    /// Walks the digits once, counting each run of equal digits and emitting `count, digit`
    /// when the run ends. The final run is flushed after the loop.
    public func process(_ input: [Int]) -> [Int] {
        guard var previous = input.first else { return [] }

        var output = [Int]()
        var count = 1

        for current in input.dropFirst() {
            if current == previous {
                count += 1
            } else {
                output.append(count)
                output.append(previous)
                count = 1
                previous = current
            }
        }

        output.append(count)
        output.append(previous)
        return output
    }
}
