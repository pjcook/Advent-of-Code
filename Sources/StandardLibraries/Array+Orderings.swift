public extension Array {
    /// Calls `body` once with every possible ordering (permutation) of the array's elements.
    ///
    /// Puzzles such as "visit every city once" or "seat everyone around a table" are solved by
    /// brute force: try every ordering and keep the best. This uses Heap's algorithm, which
    /// produces each ordering from the previous one with a single swap and never builds the full
    /// list of permutations in memory (there are `n!` of them).
    ///
    /// Elements are treated as distinct by position, so an array with repeated values yields
    /// repeated orderings. An empty array produces one empty ordering.
    ///
    /// The method is deliberately not called `permutations()` so it can't clash with the one from
    /// swift-algorithms in files that import both.
    ///
    /// ```swift
    /// var shortest = Int.max
    /// cities.forEachOrdering { route in
    ///     shortest = min(shortest, length(of: route))
    /// }
    /// ```
    ///
    /// - Parameter body: Called with each ordering. The order in which orderings arrive is unspecified.
    func forEachOrdering(_ body: ([Element]) throws -> Void) rethrows {
        var elements = self
        try body(elements)

        // `counters[i]` records how many swaps have been made at depth `i`.
        var counters = [Int](repeating: 0, count: elements.count)
        var depth = 1

        while depth < elements.count {
            if counters[depth] < depth {
                elements.swapAt(depth.isMultiple(of: 2) ? 0 : counters[depth], depth)
                try body(elements)
                counters[depth] += 1
                depth = 1
            } else {
                counters[depth] = 0
                depth += 1
            }
        }
    }
}
