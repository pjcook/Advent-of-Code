import Foundation

extension [ClosedRange<Int>] {
    /// Adds `range` to the array, merging it with every range it overlaps.
    ///
    /// All existing ranges that overlap `range` are removed and replaced by a single range
    /// covering all of them plus `range`. Ranges that merely touch (such as `1...3` and `4...6`)
    /// don't overlap and stay separate. The merged range is appended, so the order of the
    /// array is not preserved.
    ///
    /// ```swift
    /// var ranges = [1...3, 10...12]
    /// ranges.compress(with: 2...5)    // [10...12, 1...5]
    /// ranges.compress(with: 20...21)  // [10...12, 1...5, 20...21]
    /// ```
    public mutating func compress(with range: ClosedRange<Int>) {
        var overlaps: [ClosedRange<Int>] = []
        var indexesToRemove: [Int] = []

        for i in 0..<count {
            let a = self[i]
            if a.overlaps(range) {
                indexesToRemove.append(i)
                overlaps.append(a)
            }
        }

        for i in indexesToRemove.reversed() {
            self.remove(at: i)
        }

        let range2 = overlaps.reduce(range) { Swift.min($0.lowerBound, $1.lowerBound)...Swift.max($0.upperBound, $1.upperBound) }
        self.append(range2)
    }

    /// Merges every overlapping range in the array so that the remaining ranges are disjoint.
    ///
    /// The order of the result is not defined. Use it to count how many values are covered by a
    /// set of ranges without counting any value twice.
    ///
    /// ```swift
    /// var ranges = [3...5, 10...14, 12...18, 16...20]
    /// ranges.compress()
    /// ranges.sorted { $0.lowerBound < $1.lowerBound }   // [3...5, 10...20]
    /// ```
    public mutating func compress() {
        guard !isEmpty else { return }
        forEach { compress(with: $0) }
    }
}
