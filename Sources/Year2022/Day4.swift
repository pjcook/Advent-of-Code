import Foundation

/// Day 4: Camp Cleanup.
///
/// Each line pairs two elves' section assignments as ranges, e.g. `2-4,6-8`. Part 1 counts pairs
/// where one range fully contains the other; part 2 counts pairs whose ranges overlap at all.
/// Comparing the range endpoints answers both directly (`part1b`/`part2b` do the same with sets).
public struct Day4 {
    public init() {}

    /// Part 1: the number of pairs where one range fully contains the other.
    public func part1(_ input: [String]) -> Int {
        ranges(input).count { first, second in
            (first.lowerBound >= second.lowerBound && first.upperBound <= second.upperBound)
                || (second.lowerBound >= first.lowerBound && second.upperBound <= first.upperBound)
        }
    }

    /// Part 2: the number of pairs whose ranges overlap.
    ///
    /// Two ranges are disjoint only when one ends before the other starts, so overlap is the
    /// negation of that.
    public func part2(_ input: [String]) -> Int {
        ranges(input).count { first, second in
            first.upperBound >= second.lowerBound && first.lowerBound <= second.upperBound
        }
    }

    /// Part 1 using `Set` operations: a range contains the other if one set is a subset of the
    /// other. Much less efficient than comparing endpoints.
    public func part1b(_ input: [String]) -> Int {
        ranges(input).count { first, second in
            let a = Set(first)
            let b = Set(second)
            return a.isSubset(of: b) || a.isSuperset(of: b)
        }
    }

    /// Part 2 using `Set` operations: ranges overlap if their intersection is not empty.
    public func part2b(_ input: [String]) -> Int {
        ranges(input).count { first, second in
            !Set(first).isDisjoint(with: Set(second))
        }
    }

    /// Parses lines such as `2-4,6-8` into a pair of closed ranges. Malformed lines are skipped.
    private func ranges(_ input: [String]) -> [(ClosedRange<Int>, ClosedRange<Int>)] {
        input.compactMap { line in
            let numbers = line.components(separatedBy: ["-", ","]).compactMap(Int.init)
            guard numbers.count == 4, numbers[0] <= numbers[1], numbers[2] <= numbers[3] else { return nil }
            return (numbers[0]...numbers[1], numbers[2]...numbers[3])
        }
    }
}
