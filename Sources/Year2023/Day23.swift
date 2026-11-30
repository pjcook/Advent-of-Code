import Foundation
import StandardLibraries

public struct Day23 {
    public init() {}
    
    public func part1(_ input: [String]) -> Int {
        calculateLongestDistance(input, part2: false)
    }
    
    // Hamiltonian path problem
    public func part2(_ input: [String]) -> Int {
        calculateLongestDistance(input, part2: true)
    }
    
    func calculateLongestDistance(_ input: [String], part2: Bool) -> Int {
        let grid = Grid<String>(input)
        let start = Point(1, 0)
        let end = Point(grid.columns - 2, grid.rows - 1)
        var nodes = [Point: [Point: Int]]()
        var visited = Set<Point>()
        var queue = [start]
        while !queue.isEmpty {
            let point = queue.removeFirst()
            guard !visited.contains(point) else { continue }
            visited.insert(point)
            for next in point.cardinalNeighbors(max: grid.bottomRight) where grid[next] != "#" {
                let (p, d) = findNextTarget(start: [point, next], grid: grid)
                if !visited.contains(p) {
                    var options = nodes[point, default: [Point: Int]()]
                    options[p] = d
                    nodes[point] = options
                    queue.append(p)
                    
                    if part2 {
                        var options2 = nodes[p, default: [Point: Int]()]
                        options2[point] = d
                        nodes[p] = options2
                    }
                }
            }
        }
        
        // Index the junctions so visited ones can be tracked in a bitmask
        let points = Array(Set(nodes.keys).union(nodes.values.flatMap(\.keys)))
        let indexes = Dictionary(uniqueKeysWithValues: points.enumerated().map { ($1, $0) })
        let edges: [[(to: Int, distance: Int)]] = points.map { point in
            nodes[point, default: [:]].map { (indexes[$0.key]!, $0.value) }
        }
        guard let startIndex = indexes[start], let endIndex = indexes[end] else { return 0 }
        
        // The junction next to the end must go to the end, otherwise it can never be reached
        var finalIndex: Int?
        var finalDistance = 0
        if let last = edges.indices.first(where: { edges[$0].contains(where: { $0.to == endIndex }) && $0 != startIndex }), part2 {
            finalIndex = last
            finalDistance = edges[last].first(where: { $0.to == endIndex })!.distance
        }
        
        func longest(from current: Int, visited: UInt64) -> Int? {
            if current == endIndex { return 0 }
            if current == finalIndex { return finalDistance }
            var best: Int?
            for edge in edges[current] where visited & (1 << UInt64(edge.to)) == 0 {
                if let rest = longest(from: edge.to, visited: visited | (1 << UInt64(edge.to))) {
                    best = max(best ?? 0, rest + edge.distance)
                }
            }
            return best
        }
        
        return longest(from: startIndex, visited: 1 << UInt64(startIndex)) ?? 0
    }
    
    func findNextTarget(start: [Point], grid: Grid<String>) -> (Point, Int) {
        var history = start
        var prev = start[0]
        var next = start[1]

        while true {
            let neighbors = next.cardinalNeighbors(max: grid.bottomRight).filter {
                $0 != prev && grid[$0] != "#"
            }
            
            if neighbors.count == 1 {
                prev = next
                next = neighbors.first!
                history.append(next)
            } else {
                break
            }
        }
        
        return (history.last!, history.count - 1)
    }
}

extension Direction {
    var slope: String {
        switch self {
        case .left: "<"
        case .down: "v"
        case .right: ">"
        case .up: "^"
        }
    }
}
