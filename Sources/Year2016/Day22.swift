//
//
//  File.swift
//  
//
//  Created by PJ on 26/11/2022.
//

import Foundation
import StandardLibraries

public struct Day22 {
    public init() {}
    
    typealias NodeList = [Node]
    
    public func part1(_ input: [String]) -> Int {
        let nodes = input[2...].map(Node.init)
        var count = 0
        for n1 in nodes where n1.used > 0 {
            count += nodes.filter {
                $0.point != n1.point && $0.available >= n1.used
            }.count
        }
        return count
    }
    
    /// Breadth-first search over the positions of the empty node and the goal data only.
    /// Every other node's contents are treated as fixed: data can move into the empty node
    /// from a neighbour only if it fits, which makes oversized nodes act as walls.
    public func part2(_ input: [String]) -> Int {
        let nodes = input[2...].map(Node.init)
        guard let empty = nodes.first(where: { $0.used == 0 }) else { return 0 }
        let (_, maxPoint) = nodes.map({ $0.point }).extremes()
        let nodesByPoint = Dictionary(uniqueKeysWithValues: nodes.map { ($0.point, $0) })

        struct State: Hashable {
            let empty: Point
            let data: Point
        }

        let start = State(empty: empty.point, data: Point(maxPoint.x, 0))
        var seen: Set<State> = [start]
        var frontier = [start]
        var steps = 0

        while !frontier.isEmpty {
            var next = [State]()
            for state in frontier {
                if state.data == .zero { return steps }
                guard let emptyNode = nodesByPoint[state.empty] else { continue }
                for neighbor in state.empty.cardinalNeighbors() {
                    guard let node = nodesByPoint[neighbor], node.used <= emptyNode.size else { continue }
                    let data = neighbor == state.data ? state.empty : state.data
                    let new = State(empty: neighbor, data: data)
                    if seen.insert(new).inserted {
                        next.append(new)
                    }
                }
            }
            frontier = next
            steps += 1
        }
        return -1
    }

    struct Node: Hashable {
        let point: Point
        let size: Int
        let used: Int
        let available: Int
        let hash: String
        
        init(_ value: String) {
            let parts = value
                .replacingOccurrences(of: "     ", with: " ")
                .replacingOccurrences(of: "    ", with: " ")
                .replacingOccurrences(of: "   ", with: " ")
                .replacingOccurrences(of: "  ", with: " ")
                .replacingOccurrences(of: "T", with: "")
                .dropLast()
                .split(separator: " ")
            
            let nodeParts = parts[0].split(separator: "-")
            self.point = Point(Int(nodeParts[1].replacingOccurrences(of: "x", with: ""))!, Int(nodeParts[2].replacingOccurrences(of: "y", with: ""))!)
            self.size = Int(parts[1])!
            self.used = Int(parts[2])!
            self.available = Int(parts[3])!
            self.hash = "x:" + String(point.x) + " y:" + String(point.y) + "s:" + String(size) + "u:" + String(used) + "a:" + String(available)
        }
        
        init(point: Point, size: Int, used: Int = 0) {
            self.point = point
            self.size = size
            self.used = used
            self.available = size - used
            self.hash = "x:" + String(point.x) + " y:" + String(point.y) + "s:" + String(size) + "u:" + String(used) + "a:" + String(available)
        }
        
        func clearData() -> Node {
            Node(point: point, size: size)
        }
        
        func addData(amount: Int) -> Node {
            Node(point: point, size: size, used: used + amount)
        }
    }
}
