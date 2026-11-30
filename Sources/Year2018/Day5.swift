import StandardLibraries

/// Day 5: Alchemical Reduction.
///
/// A polymer is a string of units; adjacent units of the same letter but opposite case (`aA`,
/// `Bb`) annihilate each other, which can expose new reacting pairs. Part 1 asks how long the
/// polymer is after all reactions; part 2 asks how short it can get if every unit of one letter
/// (either case) is removed first.
///
/// Reacting is done in a single pass with a stack: each unit either cancels the unit on top of
/// the stack or is pushed on it, so newly adjacent pairs are caught immediately.
public struct Day5 {
    public init() {}

    /// Part 1: the fully reacted polymer (its `count` is the answer).
    public func part1(input: String) -> String {
        String(input.reducingPolymer)
    }

    /// Whether two units react: the same letter in opposite cases. `nil` (nothing there) never
    /// reacts.
    public func react(a: String.Element?, b: String.Element?) -> Bool {
        guard let a, let b else { return false }
        return a.isPolarOpposite(to: b)
    }

    /// Part 1: the length of the fully reacted polymer.
    public func part1_daniel(input: String) -> Int {
        input.reducingPolymer.count
    }

    /// Part 2: the shortest reacted length after removing every unit of one letter.
    ///
    /// Only letters actually present need trying; the polymer is filtered case-insensitively and
    /// then reduced as in part 1.
    public func part2_daniel(input: String) -> Int {
        let letters = Set(input.lowercased())

        return letters
            .map { letter in input.filter { $0.lowercased != letter }.reducingPolymer.count }
            .min() ?? 0
    }
}

public extension Sequence where Element == Character {
    /// The units left after all reactions, using a stack so chain reactions are handled in one
    /// pass.
    var reducingPolymer: [Character] {
        reduce(into: []) { result, character in
            if let previous = result.last, previous.isPolarOpposite(to: character) {
                result.removeLast()
            } else {
                result.append(character)
            }
        }
    }
}

public extension Character {
    /// This character in lower case, as a `Character`.
    var lowercased: Character {
        Character(String(self).lowercased())
    }

    /// Whether `character` is the same letter in the opposite case.
    func isPolarOpposite(to character: Character) -> Bool {
        self != character && lowercased == character.lowercased
    }
}
