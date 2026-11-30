//
//
//  File.swift
//  
//
//  Created by PJ on 26/11/2022.
//

import Foundation
import StandardLibraries

public final class Day11 {
    public init() {}

    public func part1(_ input: [Floor]) -> Int {
        solve(pairs: Day11.pairs(from: input))
    }
    
    public func part2(_ input: [Floor]) -> Int {
        return 1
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
    /// The zero based floors of one generator and its matching microchip.
    struct Pair: Hashable, Comparable {
        var generator: Int
        var microchip: Int
        
        static func < (lhs: Pair, rhs: Pair) -> Bool {
            (lhs.generator, lhs.microchip) < (rhs.generator, rhs.microchip)
        }
    }
    
    /// A building state. Pairs are interchangeable, so they are kept sorted to treat equivalent
    /// states as identical.
    struct State: Hashable {
        var elevator: Int
        var pairs: [Pair]
        
        var isValid: Bool {
            for pair in pairs where pair.microchip != pair.generator {
                // A microchip without its generator is fried by any other generator on its floor
                if pairs.contains(where: { $0.generator == pair.microchip }) { return false }
            }
            return true
        }
    }
    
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
        return generators.compactMap { id, generator in
            microchips[id].map { Pair(generator: generator, microchip: $0) }
        }
    }
    
    /// Breadth first search for the fewest moves to bring everything to the top floor.
    func solve(pairs: [Pair]) -> Int {
        let start = State(elevator: 0, pairs: pairs.sorted())
        let goal = State(elevator: 3, pairs: [Pair](repeating: Pair(generator: 3, microchip: 3), count: pairs.count))
        var seen: Set<State> = [start]
        var frontier = [start]
        var moves = 0
        
        while !frontier.isEmpty {
            if seen.contains(goal) { return moves }
            moves += 1
            var next = [State]()
            for state in frontier {
                for candidate in nextStates(from: state) where seen.insert(candidate).inserted {
                    next.append(candidate)
                }
            }
            frontier = next
        }
        return -1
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
        for destination in [state.elevator + 1, state.elevator - 1] where (0...3).contains(destination) {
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
