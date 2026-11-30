//
//
//  File.swift
//  
//
//  Created by PJ on 26/11/2022.
//

import Foundation
import StandardLibraries

public struct Day24 {
    public init() {}
    
    public func part1(_ input: [String]) -> Int {
        let valley = Valley(input)
        return valley.travel(from: valley.start, to: valley.end, startingAt: 0)
    }
    
    public func part2(_ input: [String]) -> Int {
        let valley = Valley(input)
        let there = valley.travel(from: valley.start, to: valley.end, startingAt: 0)
        let back = valley.travel(from: valley.end, to: valley.start, startingAt: there)
        return valley.travel(from: valley.start, to: valley.end, startingAt: back)
    }
}

extension Day24 {
    /// The valley and its blizzards. Blizzards wrap around, so whether a cell is occupied at any
    /// minute can be worked out by looking back along the row and column, rather than moving them.
    struct Valley {
        let grid: [[Character]]
        let columns: Int
        let rows: Int
        let start: Point
        let end: Point
        
        init(_ input: [String]) {
            grid = input.map(Array.init)
            columns = grid[0].count
            rows = grid.count
            start = Point(1, 0)
            end = Point(columns - 2, rows - 1)
        }
        
        /// The first minute at which an expedition leaving `from` at `time` can be standing on `to`.
        func travel(from: Point, to: Point, startingAt time: Int) -> Int {
            var time = time
            var positions: Set<Point> = [from]
            
            while !positions.contains(to) {
                time += 1
                var next = Set<Point>()
                for position in positions {
                    for candidate in [position] + position.cardinalNeighbors() where !isBlocked(candidate, at: time) {
                        next.insert(candidate)
                    }
                }
                positions = next
            }
            
            return time
        }
        
        func isBlocked(_ point: Point, at time: Int) -> Bool {
            if point == start || point == end { return false }
            guard (1..<(columns - 1)).contains(point.x), (1..<(rows - 1)).contains(point.y) else { return true }
            
            let width = columns - 2
            let height = rows - 2
            let x = point.x - 1
            let y = point.y - 1
            
            return grid[point.y][1 + (x + time) % width] == "<"
                || grid[point.y][1 + ((x - time) % width + width) % width] == ">"
                || grid[1 + (y + time) % height][point.x] == "^"
                || grid[1 + ((y - time) % height + height) % height][point.x] == "v"
        }
    }
}
