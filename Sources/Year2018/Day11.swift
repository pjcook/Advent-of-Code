import Foundation
import StandardLibraries

public struct Day11 {
    public init() {}
        
    public func part1(_ serialNumber: Int) -> Point {
        let values = calculatePowerLevels(serialNumber)
        return findLargestPowerSquare(values)
    }
    
    public func part2(_ serialNumber: Int) -> (Point, Int) {
        let values = calculatePowerLevels(serialNumber)
        return findLargestPowerSquare2(values)
    }
    
    public func calculatePowerLevels(_ serialNumber: Int) -> [Point: Int] {
        var values = [Point: Int]()
        for y in (1...300) {
            for x in (1...300) {
                let point = Point(x: x, y: y)
                let value = calculatePowerLevel(x, y, serialNumber)
                values[point] = value
            }
        }
        return values
    }
    
    public func calculatePowerLevel(_ x: Int, _ y: Int, _ serialNumber: Int) -> Int {
        let rackID = x + 10
        var powerLevel = rackID * y
        powerLevel += serialNumber
        powerLevel *= rackID
        powerLevel /= 100
        return Int(String(String(powerLevel).last!))! - 5
    }
    
    public func findLargestPowerSquare(_ values: [Point: Int]) -> Point {
        var max = 0
        var topLeft = Point.zero
        
        for y in (2..<300) {
            for x in (2..<300) {
                let point = Point(x: x, y: y)
                var value = values[point]!
                for p in Point.adjacent {
                    value += values[point + p]!
                }
                if value > max {
                    max = value
                    topLeft = point + Point(x: -1, y: -1)
                }
            }
        }
        
        return topLeft
    }
    
    public func findLargestPowerSquare2(_ values: [Point: Int]) -> (Point, Int) {
        let width = 301
        // Summed-area table: table[y * width + x] is the sum of all cells in (1...x, 1...y).
        var table = [Int](repeating: 0, count: width * width)
        for y in 1...300 {
            for x in 1...300 {
                table[y * width + x] = values[Point(x: x, y: y), default: 0]
                    + table[(y - 1) * width + x]
                    + table[y * width + x - 1]
                    - table[(y - 1) * width + x - 1]
            }
        }

        var maxValue = Int.min
        var topLeft = Point.zero
        var size = 1
        for s in 1...300 {
            for y in 1...(301 - s) {
                for x in 1...(301 - s) {
                    let x2 = x + s - 1
                    let y2 = y + s - 1
                    let value = table[y2 * width + x2]
                        - table[(y - 1) * width + x2]
                        - table[y2 * width + x - 1]
                        + table[(y - 1) * width + x - 1]
                    if value > maxValue {
                        maxValue = value
                        topLeft = Point(x: x, y: y)
                        size = s
                    }
                }
            }
        }

        return (topLeft, size)
    }
}
