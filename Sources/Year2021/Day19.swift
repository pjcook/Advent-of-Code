import Foundation
import StandardLibraries

public struct Day19 {
    public init() {}
    
    public typealias Scanners = [Scanner]
    public typealias Face = [Vector]
    
    public struct Scanner: Hashable {
        public let id: String
        public let beacons: Face
        public init(id: String = UUID().uuidString, beacons: Face) {
            self.id = id
            self.beacons = beacons
        }
    }
    
    /*
     There are "Scanners" and "Beacons". The Vectors x,y,z coordinates of the beacons relative to the scanners are in the puzzle input. The scanners could be facing in any direction with a different rotation of 90 degree rotations from each other. Scanners can only see beacons up to 1000 units away from them. You need to plot all the beacons and create a giant cube from them by matching at least 12 points for each scanner. Then orientate each scanner with scanner 0.
     
     Then count how many unique beacons there are.
     */
    public func part1(_ input: [String]) -> Int {
        let (_, allBeacons) = solve(input)
        return allBeacons.count
    }
    
    public func part2(_ input: [String]) -> Int {
        var (scannerPositions, _) = solve(input)
        var position = scannerPositions.removeLast()
        var distance = 0
        while !scannerPositions.isEmpty {
            for next in scannerPositions {
                let nextDistance = position.manhattanDistance(to: next)
                if nextDistance > distance {
                    distance = nextDistance
                }
            }
            position = scannerPositions.removeLast()
        }
        return distance
    }
    
    /*
     • Convert the input into lists of beacons relative to their scanner
     • Take the first scanner as the reference frame, and work outwards: once a scanner has been placed its beacons are known in the reference frame, so any scanner not yet placed can be compared against it.
     • To compare, take each of the 24 orientations of the unplaced scanner's beacons and, for every pair of (placed beacon, unplaced beacon), work out the shift that would make them the same point. If 12 or more pairs agree on the same shift then the orientation and shift are correct, and the shift is the position of the scanner.
     */
    public func solve(_ input: [String]) -> ([Vector], Set<Vector>) {
        var unplaced = parse(input)
        let first = unplaced.removeFirst()
        
        var scannerPositions: [Vector] = [.zero]
        var knownBeacons = Set(first.beacons)
        // Scanners whose beacons are in the reference frame and have yet to be compared against.
        var placed = [first.beacons]
        var next = 0
        
        while next < placed.count, !unplaced.isEmpty {
            let reference = placed[next]
            next += 1
            
            unplaced = unplaced.filter { scanner in
                guard let (position, beacons) = align(scanner, to: reference) else { return true }
                scannerPositions.append(position)
                knownBeacons.formUnion(beacons)
                placed.append(beacons)
                return false
            }
        }
        
        return (scannerPositions, knownBeacons)
    }
    
    /// The position of `scanner` and its beacons in the frame of `reference`, if at least 12 of
    /// their beacons coincide.
    func align(_ scanner: Scanner, to reference: Face) -> (Vector, Face)? {
        for transform in allTransforms {
            let face = scanner.beacons.map(transform)
            var votes = [Vector: Int]()
            for known in reference {
                for beacon in face {
                    let shift = known - beacon
                    let count = votes[shift, default: 0] + 1
                    if count >= 12 {
                        return (shift, face.map { $0 + shift })
                    }
                    votes[shift] = count
                }
            }
        }
        return nil
    }
    
    public var allTransforms: [(Vector) -> Vector] {
        [
            { Vector(x:  $0.x, y:  $0.y, z:  $0.z) },
            { Vector(x:  $0.x, y:  $0.z, z: -$0.y) },
            { Vector(x:  $0.x, y: -$0.y, z: -$0.z) },
            { Vector(x:  $0.x, y: -$0.z, z:  $0.y) },
            { Vector(x:  $0.y, y:  $0.x, z: -$0.z) },
            { Vector(x:  $0.y, y:  $0.z, z:  $0.x) },
            { Vector(x:  $0.y, y: -$0.x, z:  $0.z) },
            { Vector(x:  $0.y, y: -$0.z, z: -$0.x) },
            { Vector(x:  $0.z, y:  $0.x, z:  $0.y) },
            { Vector(x:  $0.z, y:  $0.y, z: -$0.x) },
            { Vector(x:  $0.z, y: -$0.x, z: -$0.y) },
            { Vector(x:  $0.z, y: -$0.y, z:  $0.x) },
            { Vector(x: -$0.x, y:  $0.y, z: -$0.z) },
            { Vector(x: -$0.x, y:  $0.z, z:  $0.y) },
            { Vector(x: -$0.x, y: -$0.y, z:  $0.z) },
            { Vector(x: -$0.x, y: -$0.z, z: -$0.y) },
            { Vector(x: -$0.y, y:  $0.x, z:  $0.z) },
            { Vector(x: -$0.y, y:  $0.z, z: -$0.x) },
            { Vector(x: -$0.y, y: -$0.x, z: -$0.z) },
            { Vector(x: -$0.y, y: -$0.z, z:  $0.x) },
            { Vector(x: -$0.z, y:  $0.x, z: -$0.y) },
            { Vector(x: -$0.z, y:  $0.y, z:  $0.x) },
            { Vector(x: -$0.z, y: -$0.x, z:  $0.y) },
            { Vector(x: -$0.z, y: -$0.y, z: -$0.x) },
        ]
    }
    
    public func calculateVectors(_ beacon: Vector, in face: Face) -> Set<Vector> {
        var vectors = Set<Vector>()
        
        for b1 in face {
            if beacon != b1 {
                vectors.insert(b1 - beacon)
            }
        }
        
        return vectors
    }
    
    public func parse(_ input: [String]) -> Scanners {
        var scanners = Scanners()
        var beacons = [Vector]()
        for i in (0..<input.count) {
            let line = input[i]
            if line.isEmpty {
                scanners.append(Scanner(beacons: beacons))
            } else if line.hasPrefix("--") {
                beacons = []
            } else {
                let components = line.split(separator: ",").map({ Int($0)! })
                beacons.append(Vector(x: components[0], y: components[1], z: components[2]))
            }
        }
        scanners.append(Scanner(beacons: beacons))
        return scanners
    }
}
