//
//
//  File.swift
//  
//
//  Created by PJ on 26/11/2022.
//

import Foundation
import InputReader
import StandardLibraries

public struct Day21 {
    public init() {}
    
    public func part1(_ input: [String], iterations: Int) -> Int {
        let rules = parse(input)
        
        // A 3x3 block becomes a 9x9 grid after 3 iterations (3 -> 4 -> 6 -> 9), which is
        // exactly nine independent 3x3 blocks. So track block counts and advance 3 steps at a time.
        var blocks: [Grid: Int] = [[".#.", "..#", "###"]: 1]
        var expansions = [Grid: [Grid]]()
        
        for _ in 0..<(iterations / 3) {
            var next = [Grid: Int]()
            for (block, count) in blocks {
                let children: [Grid]
                if let cached = expansions[block] {
                    children = cached
                } else {
                    children = split(enhance(block, steps: 3, rules: rules), by: 3)
                    expansions[block] = children
                }
                for child in children {
                    next[child, default: 0] += count
                }
            }
            blocks = next
        }
        
        // The remaining 0-2 iterations are independent per block.
        return blocks.reduce(0) { total, entry in
            let grid = enhance(entry.key, steps: iterations % 3, rules: rules)
            return total + entry.value * grid.reduce(0) { $0 + $1.count(where: { $0 == "#" }) }
        }
    }
    
    private func enhance(_ start: Grid, steps: Int, rules: Rules) -> Grid {
        var grid = start
        
        for _ in 0..<steps {
            let size = grid.count
            let dx = size % 2 == 0 ? 2 : 3
            var nextGrid = Grid()
            
            for row in split(grid, by: dx).chunks(size / dx) {
                var rows = Array(repeating: "", count: dx + 1)
                for block in row {
                    guard let output = rules[block] else { continue }
                    for i in 0..<output.count {
                        rows[i] += output[i]
                    }
                }
                nextGrid.append(contentsOf: rows)
            }
            
            grid = nextGrid
        }
        
        return grid
    }
    
    /// Splits a square grid into dx x dx blocks, in row-major order.
    private func split(_ grid: Grid, by dx: Int) -> [Grid] {
        let rows = grid.map { Array($0) }
        var blocks = [Grid]()
        for y in stride(from: 0, to: grid.count, by: dx) {
            for x in stride(from: 0, to: grid.count, by: dx) {
                blocks.append((y..<(y + dx)).map { String(rows[$0][x..<(x + dx)]) })
            }
        }
        return blocks
    }
    
    typealias Rules = [Grid : Grid]
    typealias Grid = [String]
}

private extension Array {
    func chunks(_ size: Int) -> [[Element]] {
        stride(from: 0, to: count, by: size).map { Array(self[$0..<Swift.min($0 + size, count)]) }
    }
}

extension Day21 {
    func parse(_ input: [String]) -> Rules {
        var results = [Grid: Grid]()
        
        for line in input {
            let parts = line.split(separator: " => ").map { $0.split(separator: "/").map(String.init) }
            results[parts[0]] = parts[1]
            results[parts[0].flipVertical().map({ $0 })] = parts[1]
            results[parts[0].flipHorizontal().map({ $0 })] = parts[1]
            results[parts[0].flipHorizontalAndVertical().map({ $0 })] = parts[1]
            results[parts[0].rotateLeft()] = parts[1]
            results[parts[0].rotateLeft().flipVertical().map({ $0 })] = parts[1]
            results[parts[0].rotateLeft().flipHorizontal().map({ $0 })] = parts[1]
            results[parts[0].rotateLeft().flipHorizontalAndVertical().map({ $0 })] = parts[1]
            results[parts[0].rotateLeft().rotateLeft()] = parts[1]
            results[parts[0].rotateLeft().rotateLeft().flipVertical().map({ $0 })] = parts[1]
            results[parts[0].rotateLeft().rotateLeft().flipHorizontal().map({ $0 })] = parts[1]
            results[parts[0].rotateLeft().rotateLeft().flipHorizontalAndVertical().map({ $0 })] = parts[1]
            results[parts[0].rotateLeft().rotateLeft().rotateLeft()] = parts[1]
            results[parts[0].rotateLeft().rotateLeft().rotateLeft().flipVertical().map({ $0 })] = parts[1]
            results[parts[0].rotateLeft().rotateLeft().rotateLeft().flipHorizontal().map({ $0 })] = parts[1]
            results[parts[0].rotateLeft().rotateLeft().rotateLeft().flipHorizontalAndVertical().map({ $0 })] = parts[1]
        }
        
        return results
    }
}
