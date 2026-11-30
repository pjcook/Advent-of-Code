/// Day 1: Chronal Calibration.
///
/// The input is a list of frequency changes. Part 1 sums them; part 2 repeats the list forever
/// until the running frequency reaches a value it has already had.

/// Part 1: the frequency after applying every change once, which is just their sum.
public func processFrequencyChanges(_ data: [Int]) -> Int {
    data.reduce(0, +)
}

/// Part 2: the first running frequency that is reached twice.
///
/// The list is cycled as often as needed. A set of every frequency seen so far (starting with the
/// initial 0) makes each repeat check O(1). The list must be non-empty and contain a repeat, or
/// this never returns.
public func findFirstDuplicateFrequency(_ data: [Int]) -> Int {
    var seen: Set<Int> = [0]
    var frequency = 0

    for change in data.cycled() {
        frequency += change
        if !seen.insert(frequency).inserted { return frequency }
    }

    return frequency
}

private extension Array {
    /// An endless sequence that loops over the array; empty if the array is empty.
    func cycled() -> UnfoldSequence<Element, Int> {
        sequence(state: 0) { index in
            guard !isEmpty else { return nil }
            defer { index = (index + 1) % count }
            return self[index]
        }
    }
}
