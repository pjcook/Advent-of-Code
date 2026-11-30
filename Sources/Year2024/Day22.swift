import Foundation
import StandardLibraries

// position.z is vertical axis
public struct Day22 {
    public init() {}
    
    public func part1(_ input: [Int]) -> Int {
        input.reduce(0) { $0 + calculateSecret($1, at: 2000)}
    }
    
    public func part2(_ input: [Int]) -> Int {
        // Each sequence of four price changes is packed into a base 19 number (changes are -9...9).
        let sequenceCount = 19 * 19 * 19 * 19
        var totals = [Int](repeating: 0, count: sequenceCount)
        var lastSeenBy = [Int](repeating: -1, count: sequenceCount)
        
        for (buyer, initial) in input.enumerated() {
            let prices = calculateSecrets(initial, 2000).map { $0 % 10 }
            
            for i in 4..<prices.count {
                var key = 0
                for j in (i - 3)...i {
                    key = key * 19 + (prices[j] - prices[j - 1] + 9)
                }
                
                // Only the first time a buyer sees a sequence counts.
                if lastSeenBy[key] != buyer {
                    lastSeenBy[key] = buyer
                    totals[key] += prices[i]
                }
            }
        }
        
        return totals.max() ?? 0
    }
    
    /*
     Calculate the result of multiplying the secret number by 64. Then, `mix` this result into the secret number. Finally, `prune` the secret number.
     Calculate the result of dividing the secret number by 32. Round the result down to the nearest integer. Then, `mix` this result into the secret number. Finally, `prune` the secret number.
     Calculate the result of multiplying the secret number by 2048. Then, `mix` this result into the secret number. Finally, `prune` the secret number.
     
     To `mix` a value into the secret number, calculate the bitwise XOR of the given value and the secret number. Then, the secret number becomes the result of that operation. (If the secret number is 42 and you were to mix 15 into the secret number, the secret number would become 37.)
     To `prune` the secret number, calculate the value of the secret number modulo 16777216. Then, the secret number becomes the result of that operation. (If the secret number is 100000000 and you were to `prune` the secret number, the secret number would become 16113920.)
     */
}

extension Day22 {
    public func calculateSecrets(_ value: Int, _ numberOfSecrets: Int) -> [Int] {
        var results = [Int]()
        var secret = value
        for _ in 0..<numberOfSecrets {
            secret = calculateSecret(secret)
            results.append(secret)
        }
        return results
    }
    
    public func calculateSecret(_ value: Int, at iterations: Int) -> Int {
        var secret = value
        for _ in 0..<iterations {
            secret = calculateSecret(secret)
        }
        return secret
    }
    
    public func calculateSecret(_ value: Int) -> Int {
        var secret = prune(mix(value * 64, value))
        secret = prune(mix(secret / 32, secret))
        return prune(mix(secret * 2048, secret))
    }
    
    public func mix(_ secret: Int, _ value: Int) -> Int {
        secret ^ value
    }
    
    public func prune(_ value: Int) -> Int {
        value % 16777216
    }
}
