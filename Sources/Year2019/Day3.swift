import StandardLibraries

/// One move of a wire, such as `R75`: a direction and how far to go.
public struct ManhattanInstruction {
    public enum Direction: String {
        case R, L, U, D

        /// The unit step on the map, where `U` is towards smaller `y`.
        fileprivate var step: Point {
            switch self {
            case .R: Point(1, 0)
            case .L: Point(-1, 0)
            case .U: Point(0, -1)
            case .D: Point(0, 1)
            }
        }
    }

    public let direction: Direction
    public let distance: Int

    /// Parses an instruction made of a direction letter followed by a distance.
    ///
    /// - Throws: `Errors.invalidManhattanInstruction` if the text is not in that form.
    public init(_ value: String) throws {
        guard
            let first = value.first,
            let direction = Direction(rawValue: String(first)),
            let distance = Int(value.dropFirst())
        else {
            throw Errors.invalidManhattanInstruction
        }
        self.direction = direction
        self.distance = distance
    }
}

/// A coordinate on the wire map.
public struct GridRef: Hashable {
    public let x: Int
    public let y: Int
}

// Day 3: Crossed Wires.
//
// Two wires leave a central port and follow lists of moves. Part 1 asks for the intersection
// closest to the port by Manhattan distance; part 2 for the intersection reached in the fewest
// combined steps along both wires.

/// The path of a single wire: its instructions and how far it strays from the port.
public struct WireData {
    /// How far a wire (or several wires combined) reaches in each direction from the port.
    ///
    /// It is the size of the grid needed to hold the wires, with `origin` being where the port sits.
    public struct DirectionRange: Equatable {
        public let up: Int
        public let down: Int
        public let left: Int
        public let right: Int

        public init(up: Int, down: Int, left: Int, right: Int) {
            self.up = up
            self.down = down
            self.left = left
            self.right = right
        }

        /// The width of the grid needed, including the port's column.
        public var maxX: Int { left + right + 1 }
        /// The height of the grid needed, including the port's row.
        public var maxY: Int { up + down + 1 }
        /// The port's position when the top-left corner of the grid is `(0, 0)`.
        public var origin: GridRef {
            GridRef(x: left, y: up)
        }

        /// The range that is large enough to contain both `self` and `range`.
        public func maxRange(_ range: DirectionRange) -> DirectionRange {
            DirectionRange(
                up: max(up, range.up),
                down: max(down, range.down),
                left: max(left, range.left),
                right: max(right, range.right)
            )
        }

        public static let zero = DirectionRange(up: 0, down: 0, left: 0, right: 0)
    }

    public let data: [ManhattanInstruction]
    public let range: DirectionRange

    /// Parses a comma-separated list of instructions.
    public init(_ input: String) throws {
        data = try input.split(separator: ",").map { try ManhattanInstruction(String($0)) }
        range = Self.calculateRange(data)
    }

    /// Follows the instructions from the port and records the furthest point reached each way.
    public static func calculateRange(_ data: [ManhattanInstruction]) -> DirectionRange {
        var position = Point.zero
        var up = 0
        var down = 0
        var left = 0
        var right = 0

        for instruction in data {
            position = position + instruction.direction.step * instruction.distance
            up = max(up, -position.y)
            down = max(down, position.y)
            left = max(left, -position.x)
            right = max(right, position.x)
        }

        return DirectionRange(up: up, down: down, left: left, right: right)
    }
}

/// The map on which wires are drawn, and the intersections between them.
///
/// Each wire is walked one step at a time. The map remembers, per point, how many wires have
/// touched it, so intersections are the points touched by every wire. It also remembers the step
/// at which each wire first reached each point, which is what part 2 sums up.
public struct ManhattanMap {
    private let range: WireData.DirectionRange
    /// For every point touched, the number of wires that touch it.
    private var wireCounts = [GridRef: Int]()
    /// For each wire, the number of steps taken the first time it reached each point.
    private var stepsPerWire = [[GridRef: Int]]()

    /// Creates a map whose port is at `range.origin`.
    public init(_ range: WireData.DirectionRange) {
        self.range = range
    }

    /// Part 1: the Manhattan distance from the port to the closest intersection.
    public func minManhattanDistance() -> Int? {
        intersections().map { abs($0.x - range.origin.x) + abs($0.y - range.origin.y) }.min()
    }

    /// Part 2: the fewest combined steps (summed across all wires) to reach any intersection.
    ///
    /// A wire may cross the same point more than once; only its first visit counts, as that is
    /// the fewest steps that wire needs to get there.
    public func fewestSteps() -> Int? {
        intersections().map { point in
            stepsPerWire.reduce(0) { $0 + $1[point, default: 0] }
        }.min()
    }

    /// Draws `data` on the map, starting from the port.
    public mutating func plot(_ data: WireData) {
        var steps = [GridRef: Int]()
        var x = range.origin.x
        var y = range.origin.y
        var stepCount = 0

        for instruction in data.data {
            let step = instruction.direction.step
            for _ in 0..<instruction.distance {
                x += step.x
                y += step.y
                stepCount += 1
                let point = GridRef(x: x, y: y)
                if steps[point] == nil {
                    steps[point] = stepCount
                    wireCounts[point, default: 0] += 1
                }
            }
        }

        stepsPerWire.append(steps)
    }

    /// The points that every wire has touched.
    private func intersections() -> [GridRef] {
        wireCounts.filter { $0.value == stepsPerWire.count }.map(\.key)
    }
}
