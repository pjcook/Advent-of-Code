import Foundation
import StandardLibraries

public struct Day4 {
    public init() {}
    
    public func part1(_ input: String, prefix: String = "00000") -> Int? {
        guard prefix.allSatisfy({ $0 == "0" }) else {
            return (0...Int.max).first {
                generateMD5Hash(for: input + String($0)).hasPrefix(prefix)
            }
        }
        return (0...Int.max).first {
            md5HasLeadingZeros(input + String($0), count: prefix.count)
        }
    }
}
