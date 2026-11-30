/// Day 6: Tuning Trouble.
///
/// The device needs the position of the first run of distinct characters in the datastream: four
/// of them for the start-of-packet marker (part 1) and fourteen for the start-of-message marker
/// (part 2). A sliding window of that width is checked for all-different characters.
public struct Day6 {
    public init() {}

    /// Part 1: characters processed up to the end of the first 4 distinct characters.
    public func part1(_ input: String) -> Int {
        findStartSequence(input, length: 4)
    }

    /// Part 2: characters processed up to the end of the first 14 distinct characters.
    public func part2(_ input: String) -> Int {
        findStartSequence(input, length: 14)
    }

    /// The number of characters processed once the first window of `length` all-distinct
    /// characters has been read, or -1 if there is none.
    ///
    /// A window is all distinct exactly when putting it in a `Set` loses no characters.
    public func findStartSequence(_ input: String, length: Int) -> Int {
        let characters = Array(input)
        guard length > 0, characters.count >= length else { return -1 }

        for end in length...characters.count where Set(characters[(end - length)..<end]).count == length {
            return end
        }
        return -1
    }
}
