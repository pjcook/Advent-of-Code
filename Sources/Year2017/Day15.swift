//
//
//  File.swift
//  
//
//  Created by PJ on 26/11/2022.
//

import Foundation

public struct Day15 {
    public init() {}
    
    private let af: Int = 16807
    private let bf: Int = 48271
    private let dx: Int = 2147483647
    
    public func part1(a: Int, b: Int) -> Int {
        var a = a
        var b = b
        var count = 0
        
        for _ in 0..<40_000_000 {
            a = a * af % dx
            b = b * bf % dx
            
            if a & 0xFFFF == b & 0xFFFF {
                count += 1
            }
        }
        
        return count
    }
    
    public func part2(a: Int, b: Int) -> Int {
        var a = a
        var b = b
        var count = 0
        
        for _ in 0..<5_000_000 {
            repeat { a = a * af % dx } while a & 3 != 0
            repeat { b = b * bf % dx } while b & 7 != 0
            
            if a & 0xFFFF == b & 0xFFFF {
                count += 1
            }
        }
        
        return count
    }
}
