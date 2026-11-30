import StandardLibraries

/// Day 1: Historian Hysteria.
///
/// The input is two columns of location IDs. Part 1 measures how far apart the two lists are by
/// pairing the smallest of each, the second smallest of each and so on, so both lists are sorted
/// first. Part 2 computes a similarity score by weighting each left ID by how often it appears in
/// the right list, which a frequency table answers in constant time per ID.
public struct Day1 {
    public init() {}

    /// Part 1: the sum of the distances between the sorted left and right lists, pair by pair.
    ///
    /// Pairing the smallest with the smallest minimises the total distance, so sorting is the
    /// whole trick.
    public func part1(_ input: [String]) -> Int {
        let (left, right) = extractNumbers(input)
        return zip(left, right).reduce(0) { $0 + abs($1.0 - $1.1) }
    }

    /// Part 2: the similarity score, the sum of each left ID multiplied by its count in the right list.
    public func part2(_ input: [String]) -> Int {
        let (left, right) = extractNumbers(input)
        let occurrences = right.reduce(into: [Int: Int]()) { $0[$1, default: 0] += 1 }

        return left.reduce(0) { $0 + $1 * occurrences[$1, default: 0] }
    }
}

extension Day1 {
    /// Splits each line (two numbers separated by three spaces) into a left and right list, each
    /// returned in ascending order. Lines that do not hold two numbers are ignored.
    public func extractNumbers(_ input: [String]) -> ([Int], [Int]) {
        var left = [Int]()
        var right = [Int]()

        for line in input {
            let numbers = line.split(separator: " ").compactMap { Int($0) }
            guard numbers.count == 2 else { continue }
            left.append(numbers[0])
            right.append(numbers[1])
        }

        return (left.sorted(), right.sorted())
    }
}
