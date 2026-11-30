import Foundation
import StandardLibraries

public struct Day20 {
    public typealias Map = [Point:Tile]
    public typealias Route = [Point:Point]
    public init() {}
    
    public func part1(_ input: String) -> Int {
        distances(input).values.max() ?? 0
    }
    
    public func part2(_ input: String) -> Int {
        distances(input).values.count(where: { $0 >= 1000 })
    }
    
    /// Walks the regex once, recording the fewest doors needed to reach each room.
    public func distances(_ input: String) -> [Point: Int] {
        var distances = [Point.zero: 0]
        var position = Point.zero
        var stack = [Point]()
        
        for c in input {
            switch c {
            case "N", "E", "S", "W":
                let step: Point
                switch c {
                case "N": step = Point(0, -1)
                case "E": step = Point(1, 0)
                case "S": step = Point(0, 1)
                default: step = Point(-1, 0)
                }
                let next = position + step
                let distance = distances[position, default: 0] + 1
                distances[next] = min(distances[next, default: Int.max], distance)
                position = next
            case "(":
                stack.append(position)
            case "|":
                if let start = stack.last { position = start }
            case ")":
                if let start = stack.popLast() { position = start }
            default:
                continue
            }
        }
        return distances
    }
    
    public func findThousandth(_ route: Route) -> Point {
        var route = route
        var point = route.first(where: { $0.value == .zero })!.key
        route.removeValue(forKey: point)
        var count = 1
        while count < 1000 {
            count += 1
            point = route.first(where: { $0.value == point })!.key
            route.removeValue(forKey: point)
        }
        return point
    }
    
    public func findEnd(_ route: Route) -> Point {
        var route = route
        var point = route.first(where: { $0.value == .zero })!.key
        route.removeValue(forKey: point)
        while !route.isEmpty {
            point = route.first(where: { $0.value == point })!.key
            route.removeValue(forKey: point)
        }
        return point
    }
}

extension Day20 {
    public func draw(_ map: Map) {
        let minX = map.keys.sorted(by: { $0.x < $1.x }).first!.x
        let maxX = map.keys.sorted(by: { $0.x > $1.x }).first!.x
        let minY = map.keys.sorted(by: { $0.y < $1.y }).first!.y
        let maxY = map.keys.sorted(by: { $0.y > $1.y }).first!.y
        
        for y in (minY...maxY) {
            var line = ""
            for x in (minX...maxX) {
                let point = Point(x,y)
                line.append(map[point, default: .unknown].rawValue)
            }
            print(line)
        }
        print()
    }
}

extension Day20 {
    public func findRoutes(_ map: Map, point: Point, currentRoute: Route) -> [Route] {
        var routes = [Route]()
        var continuing = false
        for p in Tile.possibleDoors {
            let next = point + p + p
            if let tile = map[point + p], tile != .wall, currentRoute[next] == nil {
                continuing = true
                var route = currentRoute
                route[next] = point
                routes.append(contentsOf: findRoutes(map, point: next, currentRoute: route))
            }
        }
        
        if !continuing {
            routes.append(currentRoute)
        }
        
        return routes
    }
    
    public func buildMap(_ input: String) -> Map {
        var map = Map()
        
        let point = Point.zero
        add(point, tile: .location, map: &map)
        _ = process(input, point: point, map: &map)
        for item in map.filter({ $0.value == .unknown }) {
            map[item.key] = .wall
        }
        return map
    }
    
    public func process(_ input: String, point: Point, map: inout Map, depth: Int = 1) -> String? {
        var remaining = input
        var next = point
        // possible options ^NEWS(|)$
        while !remaining.isEmpty {
//            print("Depth", depth)
//            draw(map)
            let c = remaining.removeFirst()
            switch c {
            case "^": continue
                
            case "N":
                next = next + Point(0,-1)
                add(next, tile: .doorH, map: &map)
                next = next + Point(0,-1)
                add(next, tile: .room, map: &map)
                
            case "E":
                next = next + Point(1, 0)
                add(next, tile: .doorV, map: &map)
                next = next + Point(1, 0)
                add(next, tile: .room, map: &map)
                
            case "W":
                next = next + Point(-1,0)
                add(next, tile: .doorV, map: &map)
                next = next + Point(-1,0)
                add(next, tile: .room, map: &map)
                
            case "S":
                next = next + Point(0, 1)
                add(next, tile: .doorH, map: &map)
                next = next + Point(0, 1)
                add(next, tile: .room, map: &map)
                
            case "(":
                if let result = process(remaining, point: next, map: &map, depth: depth+1) {
                    remaining = result
                } else {
                    return nil
                }
                
            case "|":
                next = point
                
            case ")":
                return remaining
                
            case "$": return nil
            default: continue
            }
        }
        return nil
    }
    
    public func add(_ point: Point, tile: Tile, map: inout Map) {
        switch tile {
        case .room, .location:
            map[point] = tile
            for p in Tile.corners {
                map[point + p] = .wall
            }
            for p in Tile.possibleDoors {
                if map[point + p] == nil {
                    map[point + p] = .unknown
                }
            }
                                            
        case .unknown, .wall, .doorV, .doorH:
            map[point] = tile
        }
    }
}

extension Day20 {
    public enum Tile: Character {
        case room = "."
        case wall = "#"
        case doorV = "|"
        case doorH = "-"
        case location = "X"
        case unknown = "?"
        
        public static let corners = [
            Point(-1,-1),
            Point(1,-1),
            Point(-1,1),
            Point(1,1)
        ]
        
        public static let possibleDoors = [
            Point(-1,0),
            Point(1,0),
            Point(0,-1),
            Point(0,1)
        ]
    }
}
