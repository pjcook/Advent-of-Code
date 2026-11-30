//
//
//  File.swift
//  
//
//  Created by PJ on 26/11/2022.
//

import Foundation
import StandardLibraries

public class Day16 {
    public init() {}
    
    public func part1(_ input: String) -> Int {
        bestPressures(chambers: parse(input), minutes: 30).values.max() ?? 0
    }
    
    public func part2(_ input: String) -> Int {
        let best = bestPressures(chambers: parse(input), minutes: 26)
            .sorted(by: { $0.value > $1.value })
        var result = 0
        
        // Sorted by value, so once a pair can't beat the result neither can any later partner
        for (i, me) in best.enumerated() {
            if me.value * 2 <= result { break }
            for elephant in best[(i + 1)...] {
                if me.value + elephant.value <= result { break }
                if me.key & elephant.key == 0 {
                    result = me.value + elephant.value
                }
            }
        }
        
        return result
    }
}

extension Day16 {
    public struct Destination: Hashable {
        public let id: String
        public let distance: Int
    }
    
    public struct Node: Hashable {
        public let id: String
        public let flowRate: Int
        public let destinations: [Destination]
        public let valveOpen: Bool
    }
    
    public struct Chamber: Hashable, CustomDebugStringConvertible {
        public let id: String
        public let flowRate: Int
        public let tunnels: [String]
        public let valveOpen: Bool
        
        public init(id: String, tunnels: [String], flowRate: Int, valveOpen: Bool = false) {
            self.id = id
            self.tunnels = tunnels
            self.flowRate = flowRate
            self.valveOpen = valveOpen
        }
        
        public func openValue() -> Chamber {
            Chamber(id: id, tunnels: tunnels, flowRate: flowRate, valveOpen: true)
        }
        
        public var debugDescription: String {
            "\(id); \(flowRate); \(tunnels.joined(separator: ","));"
        }
    }
    
    /// The most pressure that can be released in `minutes` for every set of opened valves, with the
    /// set represented as a bitmask over the valves that have a flow rate.
    func bestPressures(chambers: [String: Chamber], minutes: Int) -> [Int: Int] {
        let valves = chambers.values.filter { $0.flowRate > 0 }.sorted(by: { $0.id < $1.id })
        let sources = ["AA"] + valves.map(\.id)
        
        // Walking distance between the start and every valve
        let distances: [[Int]] = sources.map { source in
            var distance = [source: 0]
            var queue = [source]
            var head = 0
            while head < queue.count {
                let current = queue[head]
                head += 1
                for next in chambers[current]?.tunnels ?? [] where distance[next] == nil {
                    distance[next] = distance[current]! + 1
                    queue.append(next)
                }
            }
            return valves.map { distance[$0.id] ?? Int.max / 2 }
        }
        
        var best = [Int: Int]()
        
        // `position` is an index into `sources`; valve `i` is source `i + 1`
        func visit(position: Int, timeLeft: Int, opened: Int, pressure: Int) {
            best[opened] = max(best[opened] ?? 0, pressure)
            for (i, valve) in valves.enumerated() where opened & (1 << i) == 0 {
                let remaining = timeLeft - distances[position][i] - 1
                guard remaining > 0 else { continue }
                visit(position: i + 1, timeLeft: remaining, opened: opened | (1 << i), pressure: pressure + remaining * valve.flowRate)
            }
        }
        
        visit(position: 0, timeLeft: minutes, opened: 0, pressure: 0)
        return best
    }
    
    public func compressGraph(chambers: [String: Chamber]) -> [String: Node] {
        var results = [String: Node]()
        let valveChambers = chambers.filter({ $0.value.flowRate > 0 || $0.value.id == "AA" })

        for valveChamber in valveChambers {
            var destinations = [Destination]()
            var distance = 1
            for chamberId in valveChamber.value.tunnels {
                var nextId = chamberId
                var prevId = valveChamber.key
                while true {
                    let node = chambers[nextId]!
                    if node.id != "AA", node.flowRate == 0 {
                        distance += 1
                        let id = node.tunnels.first(where: { $0 != prevId })!
                        prevId = nextId
                        nextId = id
                    } else {
                        destinations.append(Destination(id: node.id, distance: distance))
                        break
                    }
                }
            }
            results[valveChamber.value.id] = Node(id: valveChamber.value.id, flowRate: valveChamber.value.flowRate, destinations: destinations, valveOpen: false)
        }
        
        return results
    }
    
    public func parse(_ input: String) -> [String: Chamber] {
        var output = [String: Chamber]()
        let lines = input
            .replacingOccurrences(of: "Valve ", with: "")
            .replacingOccurrences(of: " has flow rate=", with: "|")
            .replacingOccurrences(of: "; tunnel leads to valve ", with: "|")
            .replacingOccurrences(of: "; tunnels lead to valves ", with: "|")
            .components(separatedBy: "\n")
        
        for line in lines where !line.isEmpty {
            let parts = line.components(separatedBy: "|")
            let destinations = parts[2].components(separatedBy: ", ")
            output[parts[0]] = Chamber(id: parts[0], tunnels: destinations, flowRate: Int(parts[1])!)
        }
        
        return output
    }
}
