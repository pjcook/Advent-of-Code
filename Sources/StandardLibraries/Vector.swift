import Foundation

/// A position or offset in 3D integer space.
///
/// `Vector` is `Hashable`, so it works as a dictionary key or set member, and supports the usual arithmetic.
/// Unlike ``Point``, the `y` axis here points **up** (see ``Direction/up``).
///
/// ```swift
/// let a = Vector(1, 2, 3)
/// let b = Vector(x: 4, y: 5, z: 6)
/// a + b          // (5,7,9)
/// b - a          // (3,3,3)
/// a * 2          // (2,4,6)
/// a.manhattanDistance(to: b)   // 9
/// ```
public struct Vector: Hashable, Comparable {
    public let x: Int
    public let y: Int
    public let z: Int

    public init(_ x: Int, _ y: Int, _ z: Int) {
        self.x = x
        self.y = y
        self.z = z
    }

    public init(x: Int, y: Int, z: Int) {
        self.x = x
        self.y = y
        self.z = z
    }

    /// Creates a vector from three strings, such as the pieces of `"1,2,3"` split on commas.
    ///
    /// Traps unless there are exactly three parts and each is a valid integer.
    ///
    /// ```swift
    /// Vector("1,2,3".split(separator: ",").map(String.init))   // (1,2,3)
    /// ```
    public init(_ parts: [String]) {
        precondition(parts.count == 3)
        self.x = Int(parts[0])!
        self.y = Int(parts[1])!
        self.z = Int(parts[2])!
    }
}

extension Vector: CustomStringConvertible {
    public var description: String {
        "(\(x),\(y),\(z))"
    }
}

// MARK: - Arithmetic and comparison
public extension Vector {
    static func + (lhs: Vector, rhs: Vector) -> Vector {
        return Vector(x: lhs.x + rhs.x, y: lhs.y + rhs.y, z: lhs.z + rhs.z)
    }

    static func - (lhs: Vector, rhs: Vector) -> Vector {
        return Vector(x: lhs.x - rhs.x, y: lhs.y - rhs.y, z: lhs.z - rhs.z)
    }

    /// Component-wise multiplication (not a dot or cross product).
    static func * (lhs: Vector, rhs: Vector) -> Vector {
        return Vector(x: lhs.x * rhs.x, y: lhs.y * rhs.y, z: lhs.z * rhs.z)
    }

    static func * (lhs: Vector, rhs: Int) -> Vector {
        return Vector(x: lhs.x * rhs, y: lhs.y * rhs, z: lhs.z * rhs)
    }

    static func * (lhs: Int, rhs: Vector) -> Vector {
        return Vector(x: lhs * rhs.x, y: lhs * rhs.y, z: lhs * rhs.z)
    }

    // The ordering operators compare straight-line distance from the origin, whereas `==` compares the
    // components. Two different vectors the same distance away are therefore neither `<` nor `>` nor `==`.

    /// Whether `lhs` is closer to the origin than `rhs`, by straight-line distance.
    ///
    /// Equal distances aren't ordered, so sorting vectors puts them in distance order but leaves ties in no
    /// particular order.
    static func < (lhs: Vector, rhs: Vector) -> Bool {
        zero.distance(to: lhs) < zero.distance(to: rhs)
    }

    static func > (lhs: Vector, rhs: Vector) -> Bool {
        zero.distance(to: lhs) > zero.distance(to: rhs)
    }

    static func <= (lhs: Vector, rhs: Vector) -> Bool {
        zero.distance(to: lhs) <= zero.distance(to: rhs)
    }

    static func >= (lhs: Vector, rhs: Vector) -> Bool {
        zero.distance(to: lhs) >= zero.distance(to: rhs)
    }

    static func == (lhs: Vector, rhs: Vector) -> Bool {
        lhs.x == rhs.x && lhs.y == rhs.y && lhs.z == rhs.z
    }
}

// MARK: - Neighbours and distance
public extension Vector {
    /// The up to six vectors that share a face with this one (one step along a single axis).
    ///
    /// - Parameters:
    ///   - allowNegative: When `false` (the default), neighbours with a negative coordinate are left out.
    ///   - max: Exclusive upper bounds. Any neighbour with a coordinate at or beyond the matching value is left out.
    ///     `nil` means no upper limit.
    ///
    /// ```swift
    /// Vector(0, 0, 0).cardinalNeighbours()                          // (1,0,0), (0,1,0), (0,0,1)
    /// Vector(0, 0, 0).cardinalNeighbours(true).count                // 6
    /// Vector(1, 1, 1).cardinalNeighbours(max: Vector(2, 2, 2))      // (0,1,1), (1,0,1), (1,1,0)
    /// ```
    func cardinalNeighbours(_ allowNegative: Bool = false, max: Vector? = nil) -> Set<Vector> {
        var result = Set<Vector>()
        for direction in Vector.cardinalNeighbours {
            let neighbour = direction + self
            if !allowNegative && (neighbour.x < 0 || neighbour.y < 0 || neighbour.z < 0) {
                continue
            }
            if let max, neighbour.x >= max.x || neighbour.y >= max.y || neighbour.z >= max.z {
                continue
            }
            result.insert(neighbour)
        }
        return result
    }

    /// The six unit steps along each axis. `y` is up and `z` is towards the viewer ("forwards").
    enum Direction {
        public static let up = Vector(x: 0,y: 1,z: 0)
        public static let down = Vector(x: 0,y: -1,z: 0)
        public static let left = Vector(x: -1,y: 0,z: 0)
        public static let right = Vector(x: 1,y: 0,z: 0)
        public static let forwards = Vector(x: 0,y: 0,z: 1)
        public static let backwards = Vector(x: 0,y: 0,z: -1)
        public static let all = [up, down, left, right, forwards, backwards]
    }

    /// The origin, `(0, 0, 0)`.
    static let zero = Vector(x: 0, y: 0, z: 0)

    /// The six unit steps along each axis as a set. Add one to a vector to get a face neighbour.
    static let cardinalNeighbours: Set<Vector> = {
        Set(Direction.all)
    }()

    /// The 26 offsets around the origin (every combination of -1, 0 and 1 except `(0, 0, 0)`), including diagonals.
    static let adjacent: Set<Vector> = {
        var items = Set<Vector>()
            for z in (-1...1) {
                for y in (-1...1) {
                    for x in (-1...1) {
                        items.insert(Vector(x: x, y: y, z: z))
                    }
                }
            }
        items.remove(.zero)
        return items
    }()

    /// The number of steps along the axes needed to reach `to`: the sum of the differences on each axis.
    ///
    /// ```swift
    /// Vector(0, 0, 0).manhattanDistance(to: Vector(1, -2, 3))   // 6
    /// ```
    func manhattanDistance(to: Vector) -> Int {
        return abs(x - to.x) + abs(y - to.y) + abs(z - to.z)
    }

    /// The straight-line (Euclidean) distance to `to`.
    func distance(to: Vector) -> Double {
        sqrt(pow(Double(x - to.x), 2) + pow(Double(y - to.y), 2) + pow(Double(z - to.z), 2))
    }
}

// MARK: - Bounds
public extension Collection where Element == Vector {
    /// The smallest and largest value on each axis as a pair of corner vectors, `(min, max)`.
    ///
    /// The corners are the bounds of the whole collection and usually aren't members of it. For an empty
    /// collection the minimum is `Int.max` and the maximum is `Int.min` on every axis.
    ///
    /// ```swift
    /// [Vector(1, 5, 3), Vector(4, 2, 9)].minMax()   // ((1,2,3), (4,5,9))
    /// ```
    func minMax() -> (Vector, Vector) {
        var minX = Int.max, minY = Int.max, minZ = Int.max
        var maxX = Int.min, maxY = Int.min, maxZ = Int.min

        self.forEach {
            minX = Swift.min(minX, $0.x)
            minY = Swift.min(minY, $0.y)
            minZ = Swift.min(minZ, $0.z)
            maxX = Swift.max(maxX, $0.x)
            maxY = Swift.max(maxY, $0.y)
            maxZ = Swift.max(maxZ, $0.z)
        }

        return (Vector(x: minX, y: minY, z: minZ), Vector(x: maxX, y: maxY, z: maxZ))
    }
}

public extension Collection where Element == Point {
    /// The smallest and largest `x` and `y` as a pair of corner points, `(min, max)`.
    ///
    /// Unlike `extremes()`, the origin isn't included unless it is in the collection. For an empty collection
    /// the minimum is `Int.max` and the maximum is `Int.min` on both axes.
    ///
    /// ```swift
    /// [Point(2, 3), Point(5, 1)].minMax()   // ((2,1), (5,3))
    /// ```
    func minMax() -> (Point, Point) {
        var minX = Int.max, minY = Int.max
        var maxX = Int.min, maxY = Int.min

        self.forEach {
            minX = Swift.min(minX, $0.x)
            minY = Swift.min(minY, $0.y)
            maxX = Swift.max(maxX, $0.x)
            maxY = Swift.max(maxY, $0.y)
        }

        return (Point(x: minX, y: minY), Point(x: maxX, y: maxY))
    }
}

// MARK: - 3D rotation
public extension Vector {
    /// Turns the vector a quarter turn around the x axis, so `(x, y, z)` becomes `(x, -z, y)`.
    ///
    /// Four turns return the original vector.
    ///
    /// ```swift
    /// Vector(0, 1, 0).rotateX()   // (0,0,1)
    /// ```
    func rotateX() -> Vector {
        Vector(x: x, y: -z, z: y)
    }

    /// Turns the vector a quarter turn around the y axis, so `(x, y, z)` becomes `(z, y, -x)`.
    ///
    /// Four turns return the original vector.
    ///
    /// ```swift
    /// Vector(1, 0, 0).rotateY()   // (0,0,-1)
    /// ```
    func rotateY() -> Vector {
        Vector(x: z, y: y, z: -x)
    }

    /// Turns the vector a quarter turn around the z axis, so `(x, y, z)` becomes `(y, -x, z)`.
    ///
    /// Four turns return the original vector. Combine the three rotations to reach all 24 orientations of a cube.
    ///
    /// ```swift
    /// Vector(1, 0, 0).rotateZ()   // (0,-1,0)
    /// ```
    func rotateZ() -> Vector {
        Vector(x: y, y: -x, z: z)
    }
}
