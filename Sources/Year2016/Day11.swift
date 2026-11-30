import StandardLibraries

/// Day 11: Radioisotope Thermoelectric Generators.
///
/// An elevator carries one or two devices at a time between four floors. A microchip is destroyed
/// if it shares a floor with a different generator while its own generator is elsewhere. The goal
/// is to bring everything to the top floor in as few moves as possible.
///
/// Breadth first search finds the fewest moves, but the number of states explodes, so states are
/// compressed: only the floors of each generator/microchip pair matter, and pairs are
/// interchangeable, so the pairs are kept sorted and equivalent states collapse into one.
public final class Day11 {
    public init() {}

    /// Part 1: the fewest moves to bring every device to the fourth floor.
    public func part1(_ input: [Floor]) -> Int {
        solve(pairs: Day11.pairs(from: input))
    }

    /// Part 2: as part 1, with an extra elerium pair and dilithium pair on the first floor.
    public func part2(_ input: [Floor]) -> Int {
        let extra = [Pair(generator: 0, microchip: 0), Pair(generator: 0, microchip: 0)]
        return solve(pairs: Day11.pairs(from: input) + extra)
    }

    public struct Floor: Hashable {
        public let id: Int
        public let devices: [Device]

        public init(id: Int, devices: [Device]) {
            self.id = id
            self.devices = devices
        }
    }

    public struct Device: Hashable {
        public let id: Character
        public let type: DeviceType
        public let key: String

        public init(id: Character, type: DeviceType) {
            self.id = id
            self.type = type
            self.key = String(id) + type.rawValue
        }
    }

    public enum DeviceType: String {
        case generator = "G"
        case microchip = "M"
    }
}

extension Day11 {
    private static let topFloor = 3

    /// The zero based floors of one generator and its matching microchip.
    struct Pair: Hashable, Comparable {
        var generator: Int
        var microchip: Int

        static func < (lhs: Pair, rhs: Pair) -> Bool {
            (lhs.generator, lhs.microchip) < (rhs.generator, rhs.microchip)
        }
    }

    /// A building state: the elevator's floor and where every pair is. Pairs are interchangeable,
    /// so they are kept sorted to treat equivalent states as identical.
    struct State: Hashable {
        var elevator: Int
        var pairs: [Pair]

        /// No microchip may be left with a foreign generator unless its own generator is there too.
        var isValid: Bool {
            for pair in pairs where pair.microchip != pair.generator {
                if pairs.contains(where: { $0.generator == pair.microchip }) { return false }
            }
            return true
        }
    }

    /// Matches each generator with its microchip, giving their zero based floors.
    static func pairs(from floors: [Floor]) -> [Pair] {
        var generators = [Character: Int]()
        var microchips = [Character: Int]()
        for floor in floors {
            for device in floor.devices {
                switch device.type {
                case .generator: generators[device.id] = floor.id - 1
                case .microchip: microchips[device.id] = floor.id - 1
                }
            }
        }
        // Pairs are interchangeable so the dictionary ordering has no effect on the result.
        return generators.compactMap { id, generator in
            microchips[id].map { Pair(generator: generator, microchip: $0) }
        }
    }

    /// Breadth first search for the fewest moves to bring everything to the top floor.
    func solve(pairs: [Pair]) -> Int {
        let start = State(elevator: 0, pairs: pairs.sorted())
        let goal = State(
            elevator: Day11.topFloor,
            pairs: [Pair](repeating: Pair(generator: Day11.topFloor, microchip: Day11.topFloor), count: pairs.count)
        )
        return BreadthFirstSearch.shortestDistance(
            from: start,
            isGoal: { $0 == goal },
            neighbours: nextStates
        ) ?? -1
    }

    /// Valid states reachable by moving one or two devices one floor up or down.
    private func nextStates(from state: State) -> [State] {
        // Devices on the elevator's floor as (pair index, isGenerator)
        var devices = [(index: Int, isGenerator: Bool)]()
        for (index, pair) in state.pairs.enumerated() {
            if pair.generator == state.elevator { devices.append((index, true)) }
            if pair.microchip == state.elevator { devices.append((index, false)) }
        }

        var results = [State]()
        for destination in [state.elevator + 1, state.elevator - 1] where (0...Day11.topFloor).contains(destination) {
            for i in devices.indices {
                for j in i..<devices.count {
                    var candidate = state
                    candidate.elevator = destination
                    for device in (i == j ? [devices[i]] : [devices[i], devices[j]]) {
                        if device.isGenerator {
                            candidate.pairs[device.index].generator = destination
                        } else {
                            candidate.pairs[device.index].microchip = destination
                        }
                    }
                    guard candidate.isValid else { continue }
                    candidate.pairs.sort()
                    results.append(candidate)
                }
            }
        }
        return results
    }
}
