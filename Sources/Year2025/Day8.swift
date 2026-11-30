import StandardLibraries

/// Day 8: Playground.
///
/// The input is the 3D position of junction boxes. Wiring them up, closest pair first, joins
/// boxes into circuits. Part 1 looks at the circuits after a fixed number of connections, and
/// part 2 finds the connection that finally joins everything into a single circuit.
///
/// Both parts need the pairs of boxes ordered by distance and a fast way to merge circuits, so
/// they share a sorted pair list and a union-find structure.
public struct Day8 {
    public init() {}

    /// Part 1: the product of the sizes of the three largest circuits after making the
    /// `iterations` closest connections.
    ///
    /// A connection between two boxes already in the same circuit still counts as one of the
    /// connections, it simply changes nothing.
    public func part1(_ input: [String], iterations: Int) -> Int {
        let boxes = parse(input)
        var circuits = Circuits(count: boxes.count)

        for pair in sortedPairs(of: boxes).prefix(iterations) {
            circuits.join(pair.first, pair.second)
        }

        return circuits.sizes.sorted(by: >).prefix(3).reduce(1, *)
    }

    /// Part 2: the product of the X coordinates of the two boxes in the connection that makes
    /// every box part of one circuit.
    public func part2(_ input: [String]) -> Int {
        let boxes = parse(input)
        var circuits = Circuits(count: boxes.count)

        for pair in sortedPairs(of: boxes) {
            circuits.join(pair.first, pair.second)

            if circuits.circuitCount == 1 {
                return boxes[pair.first].x * boxes[pair.second].x
            }
        }

        return 0
    }

    /// A pair of boxes, identified by their indexes in the box list.
    private struct Pair {
        let first: Int
        let second: Int
        let squaredDistance: Int
    }

    /// Every pair of boxes, nearest first.
    ///
    /// The squared distance orders pairs exactly like the real distance without needing floating
    /// point or a square root. Equal distances are ordered by index so the result is repeatable.
    private func sortedPairs(of boxes: [Vector]) -> [Pair] {
        var pairs: [Pair] = []
        pairs.reserveCapacity(boxes.count * (boxes.count - 1) / 2)

        for first in boxes.indices {
            for second in boxes.indices where second > first {
                let offset = boxes[first] - boxes[second]
                let squaredDistance = offset.x * offset.x + offset.y * offset.y + offset.z * offset.z
                pairs.append(Pair(first: first, second: second, squaredDistance: squaredDistance))
            }
        }

        return pairs.sorted {
            ($0.squaredDistance, $0.first, $0.second) < ($1.squaredDistance, $1.first, $1.second)
        }
    }

    /// A union-find (disjoint set) of boxes: it can merge two circuits and tell which circuit a
    /// box belongs to in close to constant time.
    private struct Circuits {
        private var parent: [Int]
        private var size: [Int]
        private(set) var circuitCount: Int

        init(count: Int) {
            parent = Array(0..<count)
            size = Array(repeating: 1, count: count)
            circuitCount = count
        }

        /// The sizes of all the circuits.
        var sizes: [Int] {
            parent.indices.filter { parent[$0] == $0 }.map { size[$0] }
        }

        /// The representative box of the circuit containing `box`, flattening the path on the way.
        private mutating func root(of box: Int) -> Int {
            var current = box
            while parent[current] != current {
                parent[current] = parent[parent[current]]
                current = parent[current]
            }
            return current
        }

        /// Merges the circuits of two boxes, attaching the smaller one to the larger.
        mutating func join(_ first: Int, _ second: Int) {
            var a = root(of: first)
            var b = root(of: second)
            guard a != b else { return }

            if size[a] < size[b] {
                swap(&a, &b)
            }
            parent[b] = a
            size[a] += size[b]
            circuitCount -= 1
        }
    }

    private func parse(_ input: [String]) -> [Vector] {
        input
            .filter { !$0.isEmpty }
            .map { Vector($0.split(separator: ",").map(String.init)) }
    }
}
