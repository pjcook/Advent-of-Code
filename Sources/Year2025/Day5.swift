import StandardLibraries

/// Day 5: Cafeteria.
///
/// The input lists ranges of fresh ingredient IDs, a blank line, then the IDs of the ingredients
/// in stock. The ranges overlap, so they are first merged into a set of separate ranges, which
/// makes both counting questions simple.
public struct Day5 {
    public init() {}

    /// Part 1: how many of the stocked ingredients fall inside a fresh range.
    public func part1(_ input: [String]) -> Int {
        let (ranges, ingredients) = parse(input)
        return ingredients.count { ingredient in ranges.contains { $0.contains(ingredient) } }
    }

    /// Part 2: how many IDs the fresh ranges cover in total.
    ///
    /// Because the merged ranges no longer overlap, no ID is counted twice, so the answer is
    /// just the sum of the range sizes.
    public func part2(_ input: [String]) -> Int {
        let (ranges, _) = parse(input)
        return ranges.reduce(0) { $0 + $1.upperBound - $1.lowerBound + 1 }
    }

    /// Splits the input at the blank line into merged fresh ranges and ingredient IDs.
    ///
    /// `compress(with:)` adds each range to the list, merging it with any it overlaps or touches.
    private func parse(_ input: [String]) -> (ranges: [ClosedRange<Int>], ingredients: [Int]) {
        let separator = input.firstIndex(of: "") ?? input.endIndex

        var ranges: [ClosedRange<Int>] = []
        for line in input[..<separator] {
            let bounds = line.split(separator: "-").compactMap { Int($0) }
            guard bounds.count == 2 else { continue }
            ranges.compress(with: bounds[0]...bounds[1])
        }

        let ingredients = input[min(separator + 1, input.endIndex)...].compactMap { Int($0) }

        return (ranges, ingredients)
    }
}
