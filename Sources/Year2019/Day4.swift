/// Day 4: Secure Container.
///
/// Counts passwords in a range that satisfy some rules: the digits never decrease from left to
/// right, and the password contains a group of adjacent matching digits. Brute force is fine
/// because the range holds only a few hundred thousand numbers.
public struct VenusPasswordCalculator {
    public init() {}

    /// How many numbers in `min...max` are valid passwords.
    public func howManyValidPasswordsInRange(min: Int, max: Int) -> Int {
        (min...max).count { isValidPassword(input: $0) }
    }

    /// Whether `input` is a valid password: digits never decrease and one digit appears in a
    /// group of exactly two.
    ///
    /// Because the digits are sorted, equal digits are always adjacent, so checking the sorted
    /// order first lets the group check simply look at run lengths.
    public func isValidPassword(input: Int) -> Bool {
        let characters = Array(String(input))
        guard characters == characters.sorted() else { return false }

        return hasOnlyTwoAdjacentIntegers(characters)
    }

    /// Whether some digit appears in a run of exactly two (part 2's stricter rule).
    ///
    /// A run of three or more equal digits does not count on its own, but a number such as
    /// `111122` is still valid because the `22` is a pair.
    public func hasOnlyTwoAdjacentIntegers(_ characters: [Character]) -> Bool {
        var runLength = 0
        var previous: Character?

        for character in characters {
            if character == previous {
                runLength += 1
            } else {
                if runLength == 2 { return true }
                previous = character
                runLength = 1
            }
        }

        return runLength == 2
    }
}
