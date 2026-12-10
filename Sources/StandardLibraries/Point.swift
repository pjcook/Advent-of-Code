import Foundation

/// A position or offset on a 2D integer grid.
///
/// `Point` follows screen conventions: `x` increases to the right and `y` increases **downwards**,
/// so row 0 is the top of a ``Grid``. It is `Hashable`, so it works as a dictionary key or set member.
///
/// ```swift
/// let start = Point(1, 2)
/// start + Point(3, 4)          // (4,6)
/// start.right()                // (2,2)
/// start.manhattanDistance(to: .zero)   // 3
/// ```
public struct Point: Hashable, Comparable, CustomStringConvertible, Codable {
    public var x: Int
    public var y: Int

    public init(_ x: Int, _ y: Int) {
        self.x = x
        self.y = y
    }

    public init(x: Int, y: Int) {
        self.x = x
        self.y = y
    }

    /// Creates a point from the `x` and `y` of a 3D vector, dropping `z`.
    public init(_ vector: Vector) {
        self.x = vector.x
        self.y = vector.y
    }

    /// The origin, `(0, 0)`.
    public static let zero: Point = Point(x: 0, y: 0)

    /// The point one step up (`y - 1`).
    public func up() -> Point { Point(x, y-1) }
    /// The point one step down (`y + 1`).
    public func down() -> Point { Point(x, y+1) }
    /// The point one step to the left (`x - 1`).
    public func left() -> Point { Point(x-1, y) }
    /// The point one step to the right (`x + 1`).
    public func right() -> Point { Point(x+1, y) }

    public var description: String { "(\(x),\(y))" }
}

extension Point: CustomDebugStringConvertible {
    public var debugDescription: String {
        return "(\(x):\(y))"
    }
}

// MARK: - Measurements
extension Point {
    /// The clockwise angle in radians, from "straight up" to the direction of `point`, in `0..<2π`.
    ///
    /// Because `y` increases downwards, up is `(0, -1)`. Right is `π/2`, down is `π` and left is `3π/2`.
    /// Sorting points by this angle puts them in the order a clockwise sweep from "up" would reach them.
    ///
    /// - Parameter startAngle: Currently unused.
    ///
    /// ```swift
    /// Point(5, 5).angle(to: Point(5, 0))   // 0        (straight up)
    /// Point(5, 5).angle(to: Point(9, 5))   // .pi / 2  (to the right)
    /// ```
    public func angle(to point: Point, _ startAngle: Double = 0) -> Double {
        let dx = point.x - x
        let dy = point.y - y
        let angle = atan2(Double(dy), Double(dx)) + .pi / 2
        return (angle + 2 * .pi).truncatingRemainder(dividingBy: 2 * .pi)
    }

    /// Every point in the rectangle between two corners, inclusive of both.
    ///
    /// The parameters are named for a y-up coordinate system, but they simply need to be the corner
    /// with the smaller `x` and `y` first and the corner with the larger values second. Traps if the
    /// first corner is greater than the second on either axis.
    ///
    /// ```swift
    /// Point.pointsIn(Point(0, 0), Point(1, 1)).count   // 4
    /// ```
    public static func pointsIn(_ topRight: Point, _ bottomLeft: Point) -> Set<Point> {
        var points = Set<Point>()

        for y in (topRight.y...bottomLeft.y) {
            for x in (topRight.x...bottomLeft.x) {
                points.insert(Point(x,y))
            }
        }

        return points
    }

    /// Whether the point lies inside, or on the edge of, the rectangle with corners `p1` and `p2`
    /// (given in any order).
    ///
    /// ```swift
    /// Point(2, 2).isInArea(p1: Point(3, 0), p2: Point(0, 3))   // true
    /// ```
    public func isInArea(p1: Point, p2: Point) -> Bool {
        let minX = min(p1.x, p2.x)
        let maxX = max(p1.x, p2.x)
        let minY = min(p1.y, p2.y)
        let maxY = max(p1.y, p2.y)
        return (minX...maxX).contains(x) && (minY...maxY).contains(y)
    }

    /// The straight-line (Euclidean) distance to `to`.
    public func distance(to: Point) -> Double {
        sqrt(pow(Double(x - to.x), 2) + pow(Double(y - to.y), 2))
    }

    /// The number of horizontal plus vertical steps needed to reach `point`.
    ///
    /// ```swift
    /// Point(1, 1).manhattanDistance(to: Point(4, 5))   // 7
    /// ```
    public func manhattanDistance(to point: Point) -> Int {
        abs(point.x - x) + abs(point.y - y)
    }

    /// The manhattan distance from the origin: `abs(x) + abs(y)`.
    public var manhattanDistance: Int {
        abs(x) + abs(y)
    }

    /// The neighbouring point at `position`, or `nil` if it falls outside `min..<max`.
    ///
    /// `min` is inclusive and `max` is exclusive on both axes.
    ///
    /// ```swift
    /// Point(0, 0).adjacent(.r, .zero, Point(5, 5))    // (1,0)
    /// Point(0, 0).adjacent(.l, .zero, Point(5, 5))    // nil
    /// ```
    public func adjacent(_ position: Position, _ min: Point, _ max: Point) -> Point? {
        let point = self + position.point
        guard point.x >= min.x && point.x < max.x && point.y >= min.y && point.y < max.y else {
            return nil
        }
        return point
    }

    /// Whether the point is inside a grid of size `max`: `0 <= x < max.x` and `0 <= y < max.y`.
    public func isValid(max: Point) -> Bool {
        return x >= 0 && x < max.x && y >= 0 && y < max.y
    }
}

// MARK: - Arithmetic and comparison
extension Point {
    public static func + (lhs: Point, rhs: Point) -> Point {
        return Point(x: lhs.x + rhs.x, y: lhs.y + rhs.y)
    }

    public static func - (lhs: Point, rhs: Point) -> Point {
        return Point(x: lhs.x - rhs.x, y: lhs.y - rhs.y)
    }

    /// Component-wise integer division.
    public static func / (lhs: Point, rhs: Point) -> Point {
        return Point(x: lhs.x / rhs.x, y: lhs.y / rhs.y)
    }

    public static func / (lhs: Point, rhs: Int) -> Point {
        return Point(x: lhs.x / rhs, y: lhs.y / rhs)
    }

    /// Component-wise multiplication (not a dot product).
    public static func * (lhs: Point, rhs: Point) -> Point {
        return Point(x: lhs.x * rhs.x, y: lhs.y * rhs.y)
    }

    public static func * (lhs: Point, rhs: Int) -> Point {
        return Point(x: lhs.x * rhs, y: lhs.y * rhs)
    }

    // The ordering operators compare both axes at once. That makes `<` a partial order: for
    // `Point(1, 5)` and `Point(2, 3)` neither `<` nor `>` is true, so don't use these to `sort`.

    /// `true` only when **both** `x` and `y` are strictly less. Not a total order, so don't use it to sort.
    public static func < (lhs: Point, rhs: Point) -> Bool {
        return lhs.x < rhs.x && lhs.y < rhs.y
    }

    /// `true` only when **both** `x` and `y` are less than or equal.
    public static func <= (lhs: Point, rhs: Point) -> Bool {
        return lhs.x <= rhs.x && lhs.y <= rhs.y
    }

    /// `true` only when **both** `x` and `y` are strictly greater. Not a total order, so don't use it to sort.
    public static func > (lhs: Point, rhs: Point) -> Bool {
        return lhs.x > rhs.x && lhs.y > rhs.y
    }

    /// `true` only when **both** `x` and `y` are greater than or equal.
    public static func >= (lhs: Point, rhs: Point) -> Bool {
        return lhs.x >= rhs.x && lhs.y >= rhs.y
    }
}

// MARK: - Moving and rotating
extension Point {
    /// Moves `distance` steps in a compass direction, treating **north as `+y`**.
    ///
    /// This is the y-up convention. Note that ``CompassDirection/point`` treats north as `-y`, and
    /// moving by a ``Direction`` is y-down too.
    ///
    /// ```swift
    /// Point(0, 0).add(direction: .n, distance: 3)   // (0,3)
    /// Point(0, 0).add(direction: .w, distance: 2)   // (-2,0)
    /// ```
    public func add(direction: CompassDirection, distance: Int = 1) -> Point {
        switch direction {
        case .n: return Point(x: x, y: y + distance)
        case .s: return Point(x: x, y: y - distance)
        case .e: return Point(x: x + distance, y: y)
        case .w: return Point(x: x - distance, y: y)
        }
    }

    /// Moves `distance` steps in a grid direction (where `up` is `-y`).
    ///
    /// ```swift
    /// Point(5, 5).add(direction: .up, distance: 2)   // (5,3)
    /// ```
    public func add(direction: Direction, distance: Int = 1) -> Point {
        self + direction.point * distance
    }

    /// Rotates around the origin counter-clockwise (when `y` increases upwards) by a multiple of 90 degrees.
    ///
    /// Angles of 90, 180 and 270 rotate; any other value, including 0 and 360, returns the point unchanged.
    ///
    /// ```swift
    /// Point(10, 4).rotateLeft(angle: 90)    // (-4,10)
    /// Point(10, 4).rotateLeft(angle: 180)   // (-10,-4)
    /// ```
    public func rotateLeft(angle: Int) -> Point {
        switch angle / 90 {
        case 1: return Point(x: -y, y: x)
        case 2: return Point(x: -x, y: -y)
        case 3: return Point(x: y, y: -x)
        default: return self
        }
    }

    /// Rotates around the origin clockwise (when `y` increases upwards) by a multiple of 90 degrees.
    ///
    /// Angles of 90, 180 and 270 rotate; any other value returns the point unchanged.
    ///
    /// ```swift
    /// Point(10, 4).rotateRight(angle: 90)   // (4,-10)
    /// ```
    public func rotateRight(angle: Int) -> Point {
        switch angle / 90 {
        case 1: return Point(x: y, y: -x)
        case 2: return Point(x: -x, y: -y)
        case 3: return Point(x: -y, y: x)
        default: return self
        }
    }

    /// Rotates left by `times` quarter turns around the origin. Only 1, 2 and 3 rotate; other values return `self`.
    ///
    /// ```swift
    /// Point(10, 4).rotateLeft(times: 1)   // (-4,10)
    /// ```
    public func rotateLeft(times: Int) -> Point {
        switch times {
        case 1: return Point(x: -y, y: x)
        case 2: return Point(x: -x, y: -y)
        case 3: return Point(x: y, y: -x)
        default: return self
        }
    }

    /// Rotates right by `times` quarter turns around the origin. Only 1, 2 and 3 rotate; other values return `self`.
    ///
    /// ```swift
    /// Point(10, 4).rotateRight(times: 1)   // (4,-10)
    /// ```
    public func rotateRight(times: Int) -> Point {
        switch times {
        case 1: return Point(x: y, y: -x)
        case 2: return Point(x: -x, y: -y)
        case 3: return Point(x: -y, y: x)
        default: return self
        }
    }

    /// The direction of the first axis-aligned step towards `point`.
    ///
    /// Horizontal differences win over vertical ones, so it's only meaningful when the points share a row or column.
    ///
    /// ```swift
    /// Point(0, 0).directionTo(Point(5, 0))   // .right
    /// Point(0, 5).directionTo(Point(0, 0))   // .up
    /// ```
    public func directionTo(_ point: Point) -> Direction {
        if x < point.x { return .right }
        if x > point.x { return .left }
        if y < point.y { return .down }
        return .up
    }
}

// MARK: - Neighbours
public extension Point {
    /// The eight offsets surrounding the origin, excluding `(0, 0)`.
    static let adjacent: Set<Point> = {
        var items = Set<Point>()
        for y in (-1...1) {
            for x in (-1...1) {
                items.insert(Point(x: x, y: y))
            }
        }
        items.remove(.zero)
        return items
    }()

    /// The orthogonal neighbours that are inside `grid` and whose value is one of `matching`.
    ///
    /// ```swift
    /// // grid:  # . #
    /// //        . . .
    /// Point(1, 1).cardinalNeighbors(in: grid, matching: ["."])   // [(0,1), (2,1)]
    /// ```
    func cardinalNeighbors<T>(in grid: Grid<T>, matching: [T]) -> Set<Point> {
        cardinalNeighbors(max: grid.bottomRight).filter { matching.contains(grid[$0]) }
    }

    /// Whether `point` is directly above, below, left or right of this point.
    ///
    /// - Note: This uses ``cardinalNeighbors(_:min:max:)`` with its defaults, so it is always
    ///   `false` when this point has a negative coordinate.
    func isCardinalNeighbor(of point: Point) -> Bool {
        cardinalNeighbors().contains(point)
    }

    /// The up to four orthogonal neighbours (up, left, right, down).
    ///
    /// - Parameters:
    ///   - allowNegative: When `true`, neighbours with negative coordinates are included and
    ///     `min` is ignored.
    ///   - min: The smallest allowed coordinates (inclusive). Defaults to the origin.
    ///   - max: The bounds of the grid (exclusive), or `nil` for no upper limit.
    ///
    /// ```swift
    /// Point(0, 0).cardinalNeighbors()                         // [(1,0), (0,1)]
    /// Point(0, 0).cardinalNeighbors(true)                     // all four
    /// Point(4, 4).cardinalNeighbors(max: Point(5, 5))         // [(3,4), (4,3)]
    /// ```
    func cardinalNeighbors(_ allowNegative: Bool = false, min: Point = .zero, max: Point? = nil) -> Set<Point> {
        return Set([
            Point(x, y-1),
            Point(x-1, y),
            Point(x+1, y),
            Point(x, y+1)
        ]
            .filter({ allowNegative || $0.x >= min.x && $0.y >= min.y })
            .filter({ max == nil || $0.x < max!.x && $0.y < max!.y })
        )
    }

    /// Every point within `size` steps in each direction (a square, including this point itself).
    ///
    /// Unlike the other neighbour functions, `maxPoint` is **inclusive** here. The result is clamped
    /// to `minPoint`...`maxPoint`; traps if this point lies beyond `maxPoint`.
    ///
    /// ```swift
    /// Point(5, 5).extremeNeighbors(size: 1).count   // 9
    /// Point(0, 0).extremeNeighbors(size: 1).count   // 4 (clamped at the origin)
    /// ```
    func extremeNeighbors(min minPoint: Point = .zero, max maxPoint: Point? = nil, size: Int) -> Set<Point> {
        var results = Set<Point>()

        for x in (max(minPoint.x, x - size)...min(x + size, maxPoint?.x ?? x + size)) {
            for y in (max(minPoint.y, y - size)...min(y + size, maxPoint?.y ?? y + size)) {
                results.insert(Point(x, y))
            }
        }

        return results
    }

    /// The up to eight surrounding points, including diagonals. Parameters work as in
    /// ``cardinalNeighbors(_:min:max:)``.
    ///
    /// ```swift
    /// Point(1, 1).neighbors().count                  // 8
    /// Point(0, 0).neighbors().count                  // 3
    /// Point(0, 0).neighbors(max: Point(1, 1)).count  // 0
    /// ```
    func neighbors(_ allowNegative: Bool = false, min: Point = .zero, max: Point? = nil) -> Set<Point> {
        Set([
            Point(x-1, y-1),
            Point(x, y-1),
            Point(x+1, y-1),
            Point(x-1, y),
            Point(x+1, y),
            Point(x-1, y+1),
            Point(x, y+1),
            Point(x+1, y+1)
        ]
            .filter({ allowNegative || $0.x >= min.x && $0.y >= min.y })
            .filter({ max == nil || $0.x < max!.x && $0.y < max!.y })
        )
    }

    /// The neighbours at the given relative `positions`, filtered like ``neighbors(_:min:max:)``.
    ///
    /// ```swift
    /// Point(2, 2).neighbors(for: [.t, .b])   // [(2,1), (2,3)]
    /// ```
    func neighbors(for positions: [Position], min: Point = .zero, max: Point? = nil, allowNegative: Bool = false) -> Set<Point> {
        Set(positions.map { self + $0.point }
            .filter({ allowNegative || $0.x >= min.x && $0.y >= min.y })
            .filter({ max == nil || $0.x < max!.x && $0.y < max!.y })
        )
    }

    /// The relative position of this point as seen from `origin`, or `nil` if it isn't one of the
    /// nine surrounding cells.
    ///
    /// ```swift
    /// Point(3, 2).position(from: Point(2, 2))   // .r
    /// ```
    func position(from origin: Point) -> Position? {
        for position in Position.all {
            if origin + position.point == self {
                return position
            }
        }
        return nil
    }

    /// The direction you travel to get from `point` to this point.
    ///
    /// Assumes the points share a row or column. Points on the same row are compared first; otherwise
    /// the result is `.down` or `.up` even if the points also differ horizontally.
    ///
    /// ```swift
    /// Point(5, 0).direction(from: Point(0, 0))   // .right
    /// Point(0, 0).direction(from: Point(0, 5))   // .up
    /// ```
    func direction(from point: Point) -> Direction {
        if y == point.y {
            if x > point.x {
                return .right
            } else {
                return .left
            }
        } else {
            if y > point.y {
                return .down
            } else {
                return .up
            }
        }
    }
}

/// One of the nine cells in a 3×3 block, named by row (top, middle, bottom) and column (left, middle, right).
///
/// `point` gives the offset from the centre cell using screen coordinates (`t` is `y - 1`).
public enum Position {
    case tl, t, tr
    case l, m, r
    case bl, b, br

    static let all: [Position] = [.tl, .t, .tr, .l, .m, .r, .bl, .b, .br]

    /// The offset of this position from the middle cell.
    public var point: Point {
        switch self {
        case .tl: return Point(x: -1, y: -1)
        case .t: return Point(x: 0, y: -1)
        case .tr: return Point(x: 1, y: -1)
        case .l: return Point(x: -1, y: 0)
        case .m: return Point(x: 0, y: 0)
        case .r: return Point(x: 1, y: 0)
        case .bl: return Point(x: -1, y: 1)
        case .b: return Point(x: 0, y: 1)
        case .br: return Point(x: 1, y: 1)
        }
    }
}

/// North, east, south and west.
///
/// - Note: `point` uses screen coordinates (north is `-y`), but `Point.add(direction:distance:)`
///   with a `CompassDirection` moves north towards `+y`.
public enum CompassDirection: Int, CaseIterable {
    case n = 0, e = 1, s = 2, w = 3
}

public extension CompassDirection {
    /// A quarter turn anticlockwise: north becomes west.
    func rotateLeft() -> CompassDirection {
        switch self {
        case .n: return .w
        case .s: return .e
        case .e: return .n
        case .w: return .s
        }
    }

    /// A quarter turn clockwise: north becomes east.
    func rotateRight() -> CompassDirection {
        switch self {
        case .n: return .e
        case .s: return .w
        case .e: return .s
        case .w: return .n
        }
    }

    /// The unit step in screen coordinates: north is `(0, -1)`, east is `(1, 0)`.
    var point: Point {
        switch self {
        case .n: return Point(0, -1)
        case .w: return Point(-1, 0)
        case .e: return Point(1, 0)
        case .s: return Point(0, 1)
        }
    }

    /// The reverse direction: north becomes south.
    var opposite: CompassDirection {
        switch self {
        case .n: return .s
        case .s: return .n
        case .e: return .w
        case .w: return .e
        }
    }

    /// Turns left by `times` quarter turns. Any number of turns, including more than four, is allowed.
    func rotateLeft(times: Int) -> CompassDirection {
        return CompassDirection(rawValue: (4 + (rawValue - (times % 4))) % 4) ?? self
    }

    /// Turns right by `times` quarter turns.
    ///
    /// `times` must not be negative; a negative value leaves the direction unchanged.
    func rotateRight(times: Int) -> CompassDirection {
        return CompassDirection(rawValue: (rawValue + times) % 4) ?? self
    }
}

/// One of the four grid directions, in screen coordinates (`up` is `y - 1`).
///
/// ```swift
/// Direction.up.point             // (0,-1)
/// Direction.up.rotateRight()     // .right
/// Direction.up.opposite          // .down
/// ```
public enum Direction: Int, Hashable, CaseIterable, CustomStringConvertible {
    case left = 0
    case down = 1
    case right = 2
    case up = 3

    /// The unit step for this direction.
    public var point: Point {
        switch self {
        case .up: return Point(0, -1)
        case .left: return Point(-1, 0)
        case .right: return Point(1, 0)
        case .down: return Point(0, 1)
        }
    }

    /// A quarter turn anticlockwise as seen on screen: up becomes left.
    public func rotateLeft() -> Direction {
        switch self {
        case .up: return .left
        case .down: return .right
        case .right: return .up
        case .left: return .down
        }
    }

    /// A quarter turn clockwise as seen on screen: up becomes right.
    public func rotateRight() -> Direction {
        switch self {
        case .up: return .right
        case .down: return .left
        case .right: return .down
        case .left: return .up
        }
    }

    /// The reverse direction.
    public var opposite: Direction {
        switch self {
            case .up:
                .down
            case .down:
                .up
            case .left:
                .right
            case .right:
                .left
        }
    }

    // Description for help debugging code
    public var description: String {
        switch self {
            case .up: "U"
            case .down: "D"
            case .left: "L"
            case .right: "R"
        }
    }

    /// Another name for ``opposite``.
    public var inverse: Direction {
        opposite
    }

    /// The direction that points away from the inside of an area when you walk its edge keeping the
    /// area on your right, which is the same as turning left. Used by ``followEdge(from:with:tiles:changedDirection:)``.
    public var emptyEdge: Direction {
        switch self {
        case .up: return .left
        case .down: return .right
        case .left: return .down
        case .right: return .up
        }
    }
}

/// A relative turn: left, right or carry straight on.
public enum MovementDirection: Int {
    case left, right, straight
}

// MARK: - Lines
public extension Point {
    // A line is defined as y = mx + b, or y = slope * x + y-intercept:
    // - Slope is rise over run, dy / dx.
    // - The y-intercept is where the line crosses the y axis, where x = 0.

    /// The slope of the line through `p1` and `p2`: `dy / dx`.
    ///
    /// A vertical line has no slope; the result is infinite (or `nan` if the points are equal).
    static func slope(p1: Point, p2: Point) -> Double {
        return Double(p2.y - p1.y) / Double(p2.x - p1.x)
    }

    /// The `y` value where a line through `p1` with the given `slope` crosses the y axis (`b = y - m * x`).
    static func yIntercept(p1: Point, slope: Double) -> Double {
        return Double(p1.y) - slope * Double(p1.x)
    }

    /// Where the lines `y = m1 * x + b1` and `y = m2 * x + b2` cross, or `nil` if they are parallel.
    ///
    /// ```swift
    /// Point.lineIntersect(m1: 1, b1: 0, m2: -1, b2: 4)   // (2.0, 2.0)
    /// ```
    static func lineIntersect(m1: Double, b1: Double, m2: Double, b2: Double) -> (Double, Double)? {
        guard m1 != m2 else { return nil }
        // Setting both lines equal gives m1 * x + b1 = m2 * x + b2, so x = (b2 - b1) / (m1 - m2).
        let x = (b2 - b1) / (m1 - m2)
        // Substitute back into either line to get y.
        let y = m1 * x + b1
        return (x,y)
    }

    /// Where the infinite line through `a1` and `a2` crosses the infinite line through `b1` and `b2`,
    /// or `nil` if they are parallel.
    ///
    /// Vertical lines aren't supported because they have no slope.
    ///
    /// ```swift
    /// Point.intersectionOfLines(a1: Point(1, 1), a2: Point(3, 3), b1: Point(1, 3), b2: Point(3, 1))
    /// // (2.0, 2.0)
    /// ```
    static func intersectionOfLines(a1: Point, a2: Point, b1: Point, b2: Point) -> (Double, Double)? {
        let m1 = Point.slope(p1: a1, p2: a2)
        let m2 = Point.slope(p1: b1, p2: b2)
        let y1 = Point.yIntercept(p1: a1, slope: m1)
        let y2 = Point.yIntercept(p1: b1, slope: m2)
        return Point.lineIntersect(m1: m1, b1: y1, m2: m2, b2: y2)
    }
}
