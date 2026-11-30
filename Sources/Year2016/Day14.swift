//
//
//  File.swift
//  
//
//  Created by PJ on 26/11/2022.
//

import CryptoKit
import Foundation
import StandardLibraries

public struct Day14 {
    public init() {}
    
    public func part1(_ input: String) -> Int {
        indexOfKey(64, input: input, stretchRounds: 0)
    }
    
    public func part2(_ input: String) -> Int {
        indexOfKey(64, input: input, stretchRounds: 2016)
    }
}

extension Day14 {
    /// What matters about a hash: its first triple and every digit that appears five in a row.
    /// Digits are stored as their hexadecimal value.
    struct HashInfo {
        var triple: UInt8?
        var quintuples: UInt16 = 0
    }
    
    private static let batchSize = 2048
    private static let lookahead = 1000
    
    /// The index producing the `number`th key, hashing in parallel batches as hashes are only
    /// ever needed in index order.
    func indexOfKey(_ number: Int, input: String, stretchRounds: Int) -> Int {
        var infos = [HashInfo]()
        var keysFound = 0
        var index = 0
        
        while true {
            if infos.count < index + Day14.lookahead + 1 {
                infos.append(contentsOf: hashInfos(input: input, from: infos.count, count: Day14.batchSize, stretchRounds: stretchRounds))
            }
            
            if let triple = infos[index].triple {
                let range = (index + 1)...(index + Day14.lookahead)
                if range.contains(where: { infos[$0].quintuples & (1 << UInt16(triple)) != 0 }) {
                    keysFound += 1
                    if keysFound == number { return index }
                }
            }
            index += 1
        }
    }
    
    private func hashInfos(input: String, from start: Int, count: Int, stretchRounds: Int) -> [HashInfo] {
        [HashInfo](unsafeUninitializedCapacity: count) { buffer, initializedCount in
            nonisolated(unsafe) let output = buffer
            DispatchQueue.concurrentPerform(iterations: count) { offset in
                output.initializeElement(at: offset, to: hashInfo(for: input + String(start + offset), stretchRounds: stretchRounds))
            }
            initializedCount = count
        }
    }
    
    private func hashInfo(for value: String, stretchRounds: Int) -> HashInfo {
        let hexDigits = Array("0123456789abcdef".utf8)
        var hex = [UInt8](repeating: 0, count: 32)
        var digest = Insecure.MD5.hash(data: Data(value.utf8))
        
        for round in 0...stretchRounds {
            if round > 0 {
                digest = Insecure.MD5.hash(data: hex)
            }
            var position = 0
            for byte in digest {
                hex[position] = hexDigits[Int(byte >> 4)]
                hex[position + 1] = hexDigits[Int(byte & 0x0F)]
                position += 2
            }
        }
        
        return check(hex: hex)
    }
    
    func check(hex: [UInt8]) -> HashInfo {
        var info = HashInfo()
        var run = 1
        
        for i in 1..<hex.count {
            run = hex[i] == hex[i - 1] ? run + 1 : 1
            let digit = hex[i] <= UInt8(ascii: "9") ? hex[i] - UInt8(ascii: "0") : hex[i] - UInt8(ascii: "a") + 10
            if run >= 3, info.triple == nil {
                info.triple = digit
            }
            if run >= 5 {
                info.quintuples |= 1 << UInt16(digit)
            }
        }
        
        return info
    }
}
