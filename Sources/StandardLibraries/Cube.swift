import Foundation

/// An axis-aligned box in 3D space, described by its minimum and maximum corners.
///
/// Corners are treated as lattice coordinates, so a cube from `(0,0,0)` to `(2,3,4)` has a size
/// of 2 × 3 × 4. All comparisons between cubes are inclusive: cubes that only touch at a face
/// are considered to overlap.
///
/// ```swift
/// let a = Cube(min: Vector(0, 0, 0), max: Vector(2, 2, 2))
/// let b = Cube(min: Vector(1, 1, 1), max: Vector(3, 3, 3))
/// a.overlapping(with: b)   // true
/// a.contains(b)            // false
/// a.dissect(with: b)       // the 7 unit cubes of `b` that are outside `a`
/// ```
public struct Cube: Hashable {
    /// The corner with the smallest `x`, `y` and `z`.
    public let min: Vector
    /// The corner with the largest `x`, `y` and `z`.
    public let max: Vector

    public init(min: Vector, max: Vector) {
        self.min = min
        self.max = max
    }

    /// Whether this cube and `other` share any space. Cubes that only touch count as overlapping.
    public func overlapping(with other: Cube) -> Bool {
        return !(other.min.x > max.x || other.max.x < min.x ||
            other.min.y > max.y || other.max.y < min.y ||
            other.min.z > max.z || other.max.z < min.z
        )
    }

    /// A cube whose minimum and maximum corners are both the origin.
    public static let zero = Cube(min: .zero, max: .zero)

    /// Whether this is the ``zero`` cube, which is used as a placeholder for "no cube".
    public var isEmpty: Bool {
        self == .zero
    }

    /// The size of the cube: width × height × depth.
    ///
    /// Despite the name this is a volume, not a surface area.
    public var area: Int {
        (max.x - min.x) * (max.y - min.y) * (max.z - min.z)
    }

    /// Whether `other` lies entirely inside this cube. A cube contains itself.
    public func contains(_ other: Cube) -> Bool {
        (min.x <= other.min.x && max.x >= other.max.x) &&
        (min.y <= other.min.y && max.y >= other.max.y) &&
        (min.z <= other.min.z && max.z >= other.max.z)
    }

    /// Splits `other` into the smaller cubes that lie outside this cube.
    ///
    /// The pieces don't overlap each other, and together with the part of `other` that is inside
    /// this cube they make up all of `other`. This is how overlapping "on/off" regions can be
    /// merged without counting any space twice.
    ///
    /// Only call this when the cubes overlap (check ``overlapping(with:)`` first); for cubes that
    /// are apart the result is empty rather than being `[other]`.
    ///
    /// ```swift
    /// let a = Cube(min: Vector(0, 0, 0), max: Vector(2, 2, 2))
    /// let b = Cube(min: Vector(1, 1, 1), max: Vector(3, 3, 3))
    /// a.dissect(with: b).map(\.area).reduce(0, +)   // 7, which is b.area (8) minus the overlap (1)
    /// ```
    public func dissect(with other: Cube) -> [Cube] {
        var spares = [Cube]()

        // Create spare cubes from any part of `other` that is outside of `self`

        var x = [Int]()
        var y = [Int]()
        var z = [Int]()

        // Find all the different values of X, Y, Z up to 4 of each
        func calcValues(a: Int, b: Int) -> [Int] {
            if a < b {  return [a,b] }
            else if a > b { return [b,a] }
            return [a]
        }

        x.append(contentsOf: calcValues(a: min.x, b: other.min.x))
        x.append(contentsOf: calcValues(a: max.x, b: other.max.x))
        y.append(contentsOf: calcValues(a: min.y, b: other.min.y))
        y.append(contentsOf: calcValues(a: max.y, b: other.max.y))
        z.append(contentsOf: calcValues(a: min.z, b: other.min.z))
        z.append(contentsOf: calcValues(a: max.z, b: other.max.z))

        // Step through each pair of values for X, Y, Z to cut off the bits outside `self`
        for xIndex in (1..<x.count) {
            let x1 = x[xIndex - 1]
            let x2 = x[xIndex]
            for yIndex in (1..<y.count) {
                let y1 = y[yIndex - 1]
                let y2 = y[yIndex]
                for zIndex in (1..<z.count) {
                    let z1 = z[zIndex - 1]
                    let z2 = z[zIndex]
                    let cube = Cube(min: Vector(x: x1, y: y1, z: z1), max: Vector(x: x2, y: y2, z: z2))

                    if !contains(cube) && other.contains(cube) {
                        // Keep spare part
                        spares.append(cube)
                    }
                }
            }
        }

        return spares
    }

    /// A copy of the cube shifted by `vector`.
    ///
    /// ```swift
    /// Cube(min: .zero, max: Vector(1, 1, 1)).move(Vector(5, 0, -2))
    /// // min (5,0,-2), max (6,1,-1)
    /// ```
    public func move(_ vector: Vector) -> Cube {
        Cube(
            min: min + vector,
            max: max + vector
        )
    }
}
