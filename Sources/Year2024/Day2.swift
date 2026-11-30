import StandardLibraries

/// Day 2: Red-Nosed Reports.
///
/// Each line is a report of levels. A report is safe when the levels are all increasing or all
/// decreasing and each step is between 1 and 3. Part 2 adds the Problem Dampener: a report is also
/// safe if removing any single level makes it safe. Reports are short, so part 2 simply tries
/// every removal.
public struct Day2 {
    public init() {}

    /// Part 1: the number of reports that are safe as they stand.
    public func part1(_ input: [String]) -> Int {
        parse(input).count { isValidSequence($0, hasFaultTolerance: false) }
    }

    /// Part 2: the number of reports that are safe, allowing one level to be removed.
    public func part2(_ input: [String]) -> Int {
        parse(input).count { isValidSequence($0, hasFaultTolerance: true) }
    }
}

extension Day2 {
    /// Whether a report is safe.
    ///
    /// A report is strictly monotonic with steps of 1...3 exactly when every adjacent difference
    /// has the same sign as the first and a magnitude of 1...3. With fault tolerance, a report
    /// that fails is retried with each level removed in turn.
    public func isValidSequence(_ list: [Int], hasFaultTolerance: Bool) -> Bool {
        if isSafe(list) { return true }
        guard hasFaultTolerance else { return false }

        return list.indices.contains { index in
            var dampened = list
            dampened.remove(at: index)
            return isSafe(dampened)
        }
    }

    /// Whether the steps between levels are all of the same sign and between 1 and 3 in size.
    private func isSafe(_ list: [Int]) -> Bool {
        guard list.count > 1 else { return true }
        let isIncreasing = list[1] > list[0]

        return zip(list, list.dropFirst()).allSatisfy { current, next in
            let step = isIncreasing ? next - current : current - next
            return (1...3).contains(step)
        }
    }

    func parse(_ input: [String]) -> [[Int]] {
        input.map { line in line.split(separator: " ").compactMap { Int($0) } }
            .filter { !$0.isEmpty }
    }
}
