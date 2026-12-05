import StandardLibraries

/// Day 4 of Advent of Code 2026: Perilous Pier.
///
/// Each barcode is a list of colours (`r`, `o`, `y`, `g`, `b`, `v`), where `?` marks a
/// colour that could not be read. A printer repeats a list of instructions (one colour
/// each) until the barcode is the required length. The cost of a barcode is the length
/// of the shortest instruction list that reproduces it, where a `?` can be printed as
/// any colour.
///
/// - Part 1 sums the cost of every line of the input, treating each line as its own
///   barcode.
/// - Part 2 joins all the lines into one long barcode and returns its cost.
///
/// ## Approach
///
/// The instructions are a repeating pattern, so the cost of a barcode is the length of
/// its shortest repeating pattern, once the `?` are allowed to match anything.
///
/// A pattern of length `p` repeats, so position `i` of the barcode is always printed by
/// instruction `i % p`. This means a length is valid when, for every instruction, all
/// the known colours at the positions it prints are the same. A `?` is ignored, as it
/// can be printed as anything.
///
/// The solution tries each length `p` in turn, from 1, and keeps one slot per
/// instruction to hold the colour seen so far. It fails the length as soon as a
/// position has a different colour to the one already in its slot. As the lengths are
/// tried in ascending order, the first valid one is the shortest.
///
/// This needs no special cases. A barcode with one colour and any number of `?`, or one
/// that is entirely `?`, is valid at length 1.
///
/// ## Complexity
///
/// Let `n` be the length of the barcode. Checking one length is O(n), and up to `n`
/// lengths are tried, so the worst case is O(n²) time and O(n) space. That is fine for
/// the puzzle input, even for the single long barcode in part 2.
public struct Day4 {
    public init() {}

    /// Part 1: the total cost of reprinting every barcode in the list.
    ///
    /// - Parameter input: One barcode per line.
    /// - Returns: The sum of ``cost(of:)`` for each barcode.
    public func part1(_ input: [String]) -> Int {
        input.reduce(0) { $0 + cost(of: $1) }
    }

    /// Part 2: the cost of reprinting the whole input as a single barcode.
    ///
    /// The line breaks in the input are not part of the barcode, so the lines are joined
    /// without a separator.
    ///
    /// - Parameter input: The lines of the one long barcode.
    /// - Returns: The cost of the joined barcode.
    public func part2(_ input: [String]) -> Int {
        cost(of: input.joined())
    }
}

public extension Day4 {
    /// The fewest instructions the printer needs to reproduce `barcode`.
    ///
    /// - Parameter barcode: The colours of the barcode, using `?` for an unreadable one.
    /// - Returns: The length of the shortest repeating pattern that matches every known
    ///   colour in `barcode`. An empty barcode costs 1.
    /// - Complexity: O(n²) in the length of the barcode, in the worst case.
    func cost(of barcode: String) -> Int {
        let colours = Array(barcode)

        for length in 1...max(1, colours.count) where isPatternValid(length: length, for: colours) {
            return length
        }

        // Unreachable: a pattern as long as the barcode always matches
        return colours.count
    }

    /// Whether a repeating pattern of `length` instructions can produce `colours`.
    ///
    /// Each position is printed by instruction `index % length`, so the barcode matches
    /// when no instruction is asked to print two different colours. A `?` places no
    /// requirement on its instruction.
    ///
    /// - Parameters:
    ///   - length: The number of instructions in the pattern.
    ///   - colours: The barcode to match.
    /// - Returns: `true` if every known colour agrees with the others that share its
    ///   instruction.
    /// - Complexity: O(n) time and O(`length`) space.
    private func isPatternValid(length: Int, for colours: [Character]) -> Bool {
        // The colour each instruction must print, once we have seen one
        var instructions = [Character?](repeating: nil, count: length)

        for (index, colour) in colours.enumerated() where colour != "?" {
            let slot = index % length
            if let existing = instructions[slot], existing != colour {
                return false
            }
            instructions[slot] = colour
        }

        return true
    }
}
