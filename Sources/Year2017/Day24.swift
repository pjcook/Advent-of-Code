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
        search(parse(input)).strongest
    }
    
    public func part2(_ input: [String]) -> Int {
        search(parse(input)).longestStrongest
    }
    
    private func parse(_ input: [String]) -> [(Int, Int)] {
        input.map {
            let parts = $0.split(separator: "/").compactMap { Int($0) }
            return (parts[0], parts[1])
        }
    }
    
    /// Depth first search over every bridge, tracking the strongest overall
    /// and the strongest of the longest.
    private func search(_ components: [(Int, Int)]) -> (strongest: Int, longestStrongest: Int) {
        var used = Array(repeating: false, count: components.count)
        var strongest = 0
        var longest = 0
        var longestStrongest = 0
        
        func extend(end: Int, strength: Int, length: Int) {
            strongest = max(strongest, strength)
            if length > longest || (length == longest && strength > longestStrongest) {
                longest = length
                longestStrongest = strength
            }
            
            for i in components.indices where !used[i] {
                let (p, q) = components[i]
                guard p == end || q == end else { continue }
                used[i] = true
                extend(end: p == end ? q : p, strength: strength + p + q, length: length + 1)
                used[i] = false
            }
        }
        
        extend(end: 0, strength: 0, length: 0)
        return (strongest, longestStrongest)
    }
}
