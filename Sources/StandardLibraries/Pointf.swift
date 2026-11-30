import Foundation

/// A position or offset on a 2D plane using `Float` coordinates.
///
/// Use ``Point`` when coordinates are whole numbers. `Pointf` is for the occasional puzzle that needs
/// fractional positions.
///
/// ```swift
/// let a = Pointf(x: 1.5, y: 2)
/// let b = a + Pointf(x: 0.5, y: 1)    // (2.0, 3.0)
/// b * 2                               // (4.0, 6.0)
/// ```
public struct Pointf: Hashable {
    public var x: Float
    public var y: Float

    public init(x: Float, y: Float) {
        self.x = x
        self.y = y
    }

    /// The origin, `(0, 0)`.
    public static let zero: Pointf = Pointf(x: 0, y: 0)
}

extension Pointf {
    /// The manhattan distance from the origin: `abs(x) + abs(y)`.
    public var manhattanDistance: Float {
        abs(x) + abs(y)
    }

    /// Whether the point is inside an area of size `max`: `0 <= x < max.x` and `0 <= y < max.y`.
    public func isValid(max: Pointf) -> Bool {
        return x >= 0 && x < max.x && y >= 0 && y < max.y
    }

    public static func + (lhs: Pointf, rhs: Pointf) -> Pointf {
        return Pointf(x: lhs.x + rhs.x, y: lhs.y + rhs.y)
    }

    public static func - (lhs: Pointf, rhs: Pointf) -> Pointf {
        return Pointf(x: lhs.x - rhs.x, y: lhs.y - rhs.y)
    }

    /// Component-wise division.
    public static func / (lhs: Pointf, rhs: Pointf) -> Pointf {
        return Pointf(x: lhs.x / rhs.x, y: lhs.y / rhs.y)
    }

    /// Component-wise multiplication (not a dot product).
    public static func * (lhs: Pointf, rhs: Pointf) -> Pointf {
        return Pointf(x: lhs.x * rhs.x, y: lhs.y * rhs.y)
    }

    public static func * (lhs: Pointf, rhs: Float) -> Pointf {
        return Pointf(x: lhs.x * rhs, y: lhs.y * rhs)
    }

    /// Moves `distance` in a compass direction, treating **north as `+y`**.
    ///
    /// ```swift
    /// Pointf.zero.add(direction: .n, distance: 2.5)   // (0.0, 2.5)
    /// ```
    public func add(direction: CompassDirection, distance: Float) -> Pointf {
        switch direction {
        case .n: return Pointf(x: x, y: y + distance)
        case .s: return Pointf(x: x, y: y - distance)
        case .e: return Pointf(x: x + distance, y: y)
        case .w: return Pointf(x: x - distance, y: y)
        }
    }

    /// Rotates around the origin counter-clockwise (when `y` increases upwards).
    ///
    /// Only angles of exactly 90, 180 and 270 degrees rotate; any other value returns the point unchanged.
    public func rotateLeft(angle: Float) -> Pointf {
        switch angle / 90 {
        case 1: return Pointf(x: -y, y: x)
        case 2: return Pointf(x: -x, y: -y)
        case 3: return Pointf(x: y, y: -x)
        default: return self
        }
    }

    /// Rotates around the origin clockwise (when `y` increases upwards).
    ///
    /// Only angles of exactly 90, 180 and 270 degrees rotate; any other value returns the point unchanged.
    public func rotateRight(angle: Float) -> Pointf {
        switch angle / 90 {
        case 1: return Pointf(x: y, y: -x)
        case 2: return Pointf(x: -x, y: -y)
        case 3: return Pointf(x: -y, y: x)
        default: return self
        }
    }

    /// Rotates left by `times` quarter turns. Only exactly 1, 2 and 3 rotate; other values return `self`.
    public func rotateLeft(times: Float) -> Pointf {
        switch times {
        case 1: return Pointf(x: -y, y: x)
        case 2: return Pointf(x: -x, y: -y)
        case 3: return Pointf(x: y, y: -x)
        default: return self
        }
    }

    /// Rotates right by `times` quarter turns. Only exactly 1, 2 and 3 rotate; other values return `self`.
    public func rotateRight(times: Float) -> Pointf {
        switch times {
        case 1: return Pointf(x: y, y: -x)
        case 2: return Pointf(x: -x, y: -y)
        case 3: return Pointf(x: -y, y: x)
        default: return self
        }
    }
}

public extension Pointf {
    /// The eight offsets surrounding the origin, excluding `(0, 0)`.
    static let adjacent: Set<Pointf> = {
        var items = Set<Pointf>()
        for y in (-1...1) {
            for x in (-1...1) {
                items.insert(Pointf(x: Float(x), y: Float(y)))
            }
        }
        items.remove(.zero)
        return items
    }()
}
