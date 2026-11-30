//
//
//  File.swift
//  
//
//  Created by PJ on 26/11/2022.
//

import Foundation
import StandardLibraries

public struct Day5 {
    public init() {}
    
    public func part1(_ input: String) -> String {
        var password = ""
        
        for hash in interestingHashes(for: input) {
            password.append(String(hash[5]))
            if password.count == 8 { break }
        }
        
        return password
    }
    
    public func part2(_ input: String) -> String {
        var password = [Int:String]()
        
        for hash in interestingHashes(for: input) {
            guard let index = Int(hash[5]), (0...7).contains(index), password[index] == nil else { continue }
            password[index] = String(hash[6])
            if password.count == 8 { break }
        }
        
        return password.sorted(by: { $0.key < $1.key }).map({ $0.value }).joined()
    }
}

extension Day5 {
    private static let batchSize = 200_000
    
    /// Every hash of `input` plus an increasing index that starts with five zeroes, in index order.
    /// Hashes are searched for in parallel batches and yielded in order.
    private func interestingHashes(for input: String) -> some Sequence<String> {
        var batchStart = 1
        return sequence(state: [String]()) { (pending: inout [String]) -> String? in
            while pending.isEmpty {
                pending = hashes(for: input, from: batchStart, count: Day5.batchSize)
                pending.reverse()
                batchStart += Day5.batchSize
            }
            return pending.popLast()
        }
    }
    
    private func hashes(for input: String, from start: Int, count: Int) -> [String] {
        let chunks = 16
        let chunkSize = count / chunks
        nonisolated(unsafe) var results = [[String]](repeating: [], count: chunks)
        let lock = NSLock()
        
        DispatchQueue.concurrentPerform(iterations: chunks) { chunk in
            var found = [String]()
            for i in (start + chunk * chunkSize)..<(start + (chunk + 1) * chunkSize) {
                let value = input + String(i)
                if md5HasLeadingZeros(value, count: 5) {
                    found.append(generateMD5Hash(for: value))
                }
            }
            lock.withLock { results[chunk] = found }
        }
        
        return results.flatMap { $0 }
    }
}
