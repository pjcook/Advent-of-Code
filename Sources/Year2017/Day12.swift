import StandardLibraries

/// Day 12: Digital Plumber.
///
/// Programs talk to each other through pipes, and the input lists the programs each one can talk
/// to directly. Pipes work in both directions and messages can be passed on, so what matters is
/// which programs are connected to each other, directly or indirectly. That is a connected
/// components problem, solved with a breadth-first search from a starting program.
public struct Day12 {
    public init() {}

    /// Part 1: the number of programs in the same group as program 0.
    public func part1(_ input: [String]) -> Int {
        let programs = parse(input)
        return group(containing: 0, in: programs).count
    }

    /// Part 2: the total number of separate groups.
    ///
    /// Programs are taken one at a time; any program not yet placed in a group starts a new one,
    /// and everything connected to it is then marked as placed.
    public func part2(_ input: [String]) -> Int {
        let programs = parse(input)
        var unassigned = Set(programs.keys)
        var groups = 0

        while let program = unassigned.first {
            unassigned.subtract(group(containing: program, in: programs))
            groups += 1
        }

        return groups
    }
}

extension Day12 {
    /// Every program that can be reached from `program` by following pipes.
    func group(containing program: Int, in programs: [Int: [Int]]) -> Set<Int> {
        BreadthFirstSearch.reachable(from: program) { programs[$0, default: []] }
    }

    /// Reads lines such as `2 <-> 0, 3, 4` into a lookup from each program to its direct pipes.
    func parse(_ input: [String]) -> [Int: [Int]] {
        var results = [Int: [Int]]()

        for line in input {
            let parts = line
                .replacing(" <-> ", with: ",")
                .replacing(", ", with: ",")
                .split(separator: ",")
                .compactMap { Int($0) }
            guard let program = parts.first else { continue }
            results[program] = Array(parts.dropFirst())
        }

        return results
    }
}
