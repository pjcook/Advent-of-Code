import StandardLibraries

/// Day 10: Knot Hash.
///
/// A circular list of numbers is "tied in knots" by reversing sections of it, with the start of
/// each section moving along by the section length plus a skip size that grows every step. Part 1
/// performs one round with the lengths given as numbers and multiplies the first two entries. Part
/// 2 is the full Knot Hash, which is provided by `String.knotHash()` in the shared library.
public struct Day10 {
    public init() {}

    /// Part 1: after one round of knotting, the product of the first two numbers in the list.
    ///
    /// Reversing a section that wraps round the end of the list is the awkward part. It is
    /// handled by reversing the list positions `start ..< start + length` taken modulo the list
    /// size, swapping the entries at each end and working inwards.
    public func part1(_ lengths: [Int], _ list: [Int]) -> Int {
        var list = list
        var position = 0

        for (skipSize, length) in lengths.enumerated() {
            for offset in 0..<(length / 2) {
                let first = (position + offset) % list.count
                let last = (position + length - 1 - offset) % list.count
                list.swapAt(first, last)
            }
            position = (position + length + skipSize) % list.count
        }

        return list[0] * list[1]
    }

    /// Part 2: the Knot Hash of the input as a 32 character hexadecimal string.
    public func part2(_ input: String) -> String {
        input.knotHash()
    }
}
