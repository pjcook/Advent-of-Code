import StandardLibraries

/// Day 24: It Hangs in the Balance.
///
/// Santa's packages must be split into groups of equal weight. The group in the passenger
/// compartment must hold as few packages as possible, and among those the one with the smallest
/// "quantum entanglement" (the product of its weights) wins. The answer is that product.
///
/// Only the passenger group needs to be optimised: the other groups just have to *exist*. So the
/// search tries group sizes smallest first, and for each size picks the smallest product whose
/// remaining packages can still be split into equal groups.
public struct Day24 {
    public init() {}

    /// Part 1: three groups.
    public func part1(_ input: [Int]) -> Int {
        idealQuantumEntanglement(of: input, groups: 3)
    }

    /// Part 2: the trunk takes a fourth group.
    public func part2(_ input: [Int]) -> Int {
        idealQuantumEntanglement(of: input, groups: 4)
    }

    private func idealQuantumEntanglement(of weights: [Int], groups: Int) -> Int {
        let target = weights.reduce(0, +) / groups
        let sorted = weights.sorted(by: >)

        for size in 1...sorted.count {
            var best: Int?

            forEachSubset(of: sorted, size: size, summingTo: target) { subset, remaining in
                let entanglement = subset.reduce(1, *)
                guard best == nil || entanglement < best! else { return }

                if canSplit(remaining, into: groups - 1, eachWeighing: target) {
                    best = entanglement
                }
            }

            // Smaller groups always beat larger ones, so the first size with a valid answer is final.
            if let best { return best }
        }
        return -1
    }

    /// Whether `weights` can be divided into `groups` groups that each weigh `target`.
    ///
    /// The last group is whatever is left, so it only needs checking once the others are found.
    private func canSplit(_ weights: [Int], into groups: Int, eachWeighing target: Int) -> Bool {
        if groups == 1 { return weights.reduce(0, +) == target }

        for size in 1...max(1, weights.count) {
            var found = false
            forEachSubset(of: weights, size: size, summingTo: target) { _, remaining in
                if !found && canSplit(remaining, into: groups - 1, eachWeighing: target) {
                    found = true
                }
            }
            if found { return true }
        }
        return false
    }

    /// Calls `body` with every subset of exactly `size` weights that adds up to `target`, along
    /// with the weights that were left out.
    ///
    /// Weights are considered in order, choosing to take or skip each one. Branches are cut off as
    /// soon as the running total exceeds `target` or too few weights remain to fill the subset.
    private func forEachSubset(of weights: [Int], size: Int, summingTo target: Int, _ body: ([Int], [Int]) -> Void) {
        var chosen = [Int]()
        var skipped = [Int]()

        func search(_ index: Int, total: Int) {
            if chosen.count == size {
                if total == target { body(chosen, skipped + weights[index...]) }
                return
            }
            guard index < weights.count, weights.count - index >= size - chosen.count else { return }

            if total + weights[index] <= target {
                chosen.append(weights[index])
                search(index + 1, total: total + weights[index])
                chosen.removeLast()
            }

            skipped.append(weights[index])
            search(index + 1, total: total)
            skipped.removeLast()
        }

        search(0, total: 0)
    }
}
