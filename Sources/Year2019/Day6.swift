/// A planet's name, e.g. `COM`, `YOU` or `SAN`.
public typealias PlanetID = String

public extension PlanetID {
    /// The root of the orbit tree.
    static let centerOfMass = PlanetID("COM")
    static let you = PlanetID("YOU")
    static let santa = PlanetID("SAN")
}

/// Day 6: Universal Orbit Map.
///
/// Each line `A)B` says B orbits A. Every object orbits exactly one other, so the map is a tree
/// rooted at `COM`. We store each planet's parent and walk up the tree as needed.
public struct UniversalOrbitMap {
    /// Maps each planet to the planet it directly orbits.
    private var orbits: [PlanetID: PlanetID] = [:]

    /// Part 1: the number of direct plus indirect orbits.
    ///
    /// A planet at depth `d` in the tree has `d` orbits (its parent, grandparent, ... up to
    /// `COM`), so the answer is the sum of every planet's depth.
    public var totalOrbits: Int {
        orbits.keys.reduce(0) { $0 + depth(of: $1) }
    }

    /// Builds the map from lines of the form `A)B`.
    public init(_ data: [String]) {
        for value in data {
            let items = value.split(separator: ")").map { PlanetID($0) }
            orbits[items[1]] = items[0]
        }
    }

    /// Part 2: the fewest orbital transfers needed to move from the object `of` orbits to the
    /// object `to` orbits.
    ///
    /// The shortest route in a tree goes up to the lowest common ancestor and back down. Both
    /// planets' chains from `COM` share a common prefix; once they diverge, every remaining step
    /// on either chain must be travelled. The `- 2` excludes the two planets themselves, as a
    /// transfer starts from the planet they orbit rather than from the planets.
    public func distance(of: PlanetID, to: PlanetID) -> Int {
        let chain1 = chain(of)
        let chain2 = chain(to)

        for i in 0..<min(chain1.count, chain2.count) where chain1[i] != chain2[i] {
            return chain1.count - i + chain2.count - i - 2
        }

        return 0
    }

    /// The number of planets between `id` and `COM`.
    private func depth(of id: PlanetID) -> Int {
        var count = 0
        var current = id
        while let parent = orbits[current] {
            count += 1
            current = parent
        }
        return count
    }

    /// The path from `COM` down to `id`, inclusive of both ends.
    private func chain(_ id: PlanetID) -> [PlanetID] {
        var path = [id]
        var current = id
        while let parent = orbits[current] {
            path.append(parent)
            current = parent
        }
        return path.reversed()
    }
}
