import Foundation
import StandardLibraries
import Testing

struct PointTests {

    // MARK: construction and arithmetic

    @Test func initializers_agree() {
        #expect(Point(1, 2) == Point(x: 1, y: 2))
        #expect(Point(Vector(3, 4, 5)) == Point(3, 4))
        #expect(Point.zero == Point(0, 0))
    }

    @Test func arithmetic() {
        #expect(Point(1, 2) + Point(3, 4) == Point(4, 6))
        #expect(Point(5, 5) - Point(2, 3) == Point(3, 2))
        #expect(Point(2, 3) * 4 == Point(8, 12))
        #expect(Point(2, 3) * Point(4, 5) == Point(8, 15))
        #expect(Point(8, 12) / 4 == Point(2, 3))
        #expect(Point(8, 12) / Point(2, 3) == Point(4, 4))
    }

    @Test func description() {
        #expect(Point(1, 2).description == "(1,2)")
        #expect(Point(1, 2).debugDescription == "(1:2)")
    }

    @Test func codable_roundTrips() throws {
        let data = try JSONEncoder().encode(Point(3, -4))
        #expect(try JSONDecoder().decode(Point.self, from: data) == Point(3, -4))
    }

    // MARK: steps

    @Test func steps_useScreenCoordinates() {
        let p = Point(5, 5)
        #expect(p.up() == Point(5, 4))
        #expect(p.down() == Point(5, 6))
        #expect(p.left() == Point(4, 5))
        #expect(p.right() == Point(6, 5))
    }

    @Test func addDirection_gridDirection_isYDown() {
        #expect(Point(5, 5).add(direction: Direction.up, distance: 2) == Point(5, 3))
        #expect(Point(5, 5).add(direction: Direction.right) == Point(6, 5))
    }

    @Test func addDirection_compassDirection_isYUp() {
        #expect(Point.zero.add(direction: CompassDirection.n, distance: 3) == Point(0, 3))
        #expect(Point.zero.add(direction: CompassDirection.s, distance: 3) == Point(0, -3))
        #expect(Point.zero.add(direction: CompassDirection.e, distance: 2) == Point(2, 0))
        #expect(Point.zero.add(direction: CompassDirection.w, distance: 2) == Point(-2, 0))
    }

    // MARK: distance

    @Test func distances() {
        #expect(Point(1, 1).manhattanDistance(to: Point(4, 5)) == 7)
        #expect(Point(-3, 4).manhattanDistance == 7)
        #expect(Point(0, 0).distance(to: Point(3, 4)) == 5)
    }

    // MARK: bounds

    @Test func isValid_isExclusiveOfMax() {
        let max = Point(3, 2)
        #expect(Point(0, 0).isValid(max: max))
        #expect(Point(2, 1).isValid(max: max))
        #expect(!Point(3, 1).isValid(max: max))
        #expect(!Point(2, 2).isValid(max: max))
        #expect(!Point(-1, 0).isValid(max: max))
    }

    @Test func isInArea_isInclusiveAndAcceptsAnyCornerOrder() {
        #expect(Point(2, 2).isInArea(p1: Point(3, 0), p2: Point(0, 3)))
        #expect(Point(0, 0).isInArea(p1: Point(0, 0), p2: Point(1, 1)))
        #expect(!Point(4, 2).isInArea(p1: Point(0, 0), p2: Point(3, 3)))
    }

    @Test func pointsIn_returnsEveryPointInRectangle() {
        let points = Point.pointsIn(Point(0, 0), Point(1, 1))
        #expect(points == [Point(0, 0), Point(1, 0), Point(0, 1), Point(1, 1)])
    }

    @Test func adjacent_respectsBounds() {
        #expect(Point(0, 0).adjacent(.r, .zero, Point(5, 5)) == Point(1, 0))
        #expect(Point(0, 0).adjacent(.l, .zero, Point(5, 5)) == nil)
        #expect(Point(4, 4).adjacent(.br, .zero, Point(5, 5)) == nil)
    }

    // MARK: neighbours

    @Test func cardinalNeighbors_defaultsExcludeNegatives() {
        #expect(Point(0, 0).cardinalNeighbors() == [Point(1, 0), Point(0, 1)])
        #expect(Point(1, 1).cardinalNeighbors().count == 4)
    }

    @Test func cardinalNeighbors_allowNegative() {
        let neighbours = Point(0, 0).cardinalNeighbors(true)
        #expect(neighbours == [Point(0, -1), Point(-1, 0), Point(1, 0), Point(0, 1)])
    }

    @Test func cardinalNeighbors_maxIsExclusive() {
        #expect(Point(4, 4).cardinalNeighbors(max: Point(5, 5)) == [Point(3, 4), Point(4, 3)])
    }

    @Test func cardinalNeighbors_customMin() {
        #expect(Point(5, 5).cardinalNeighbors(min: Point(5, 5)) == [Point(6, 5), Point(5, 6)])
    }

    @Test func cardinalNeighbors_inGrid_matching() {
        let grid: Grid<String> = Grid(["#.#",
                                       "..."])
        #expect(Point(1, 1).cardinalNeighbors(in: grid, matching: ["."]) == [Point(1, 0), Point(0, 1), Point(2, 1)])
        #expect(Point(1, 1).cardinalNeighbors(in: grid, matching: ["#"]).isEmpty)
        #expect(Point(0, 0).cardinalNeighbors(in: grid, matching: ["."]) == [Point(1, 0), Point(0, 1)])
    }

    @Test func isCardinalNeighbor() {
        #expect(Point(1, 1).isCardinalNeighbor(of: Point(1, 2)))
        #expect(!Point(1, 1).isCardinalNeighbor(of: Point(2, 2)))
        #expect(!Point(1, 1).isCardinalNeighbor(of: Point(1, 1)))
    }

    @Test func neighbors_includeDiagonals() {
        #expect(Point(1, 1).neighbors().count == 8)
        #expect(Point(0, 0).neighbors() == [Point(1, 0), Point(0, 1), Point(1, 1)])
        #expect(Point(0, 0).neighbors(max: Point(1, 1)).isEmpty)
        #expect(Point(0, 0).neighbors(true).count == 8)
    }

    @Test func neighborsForPositions_areRelativeToThePoint() {
        #expect(Point(2, 2).neighbors(for: [.t, .b]) == [Point(2, 1), Point(2, 3)])
        #expect(Point(0, 0).neighbors(for: [.t, .l, .r]) == [Point(1, 0)])
        #expect(Point(0, 0).neighbors(for: [.t, .l], allowNegative: true) == [Point(0, -1), Point(-1, 0)])
    }

    @Test func extremeNeighbors_isASquareIncludingThePoint() {
        #expect(Point(5, 5).extremeNeighbors(size: 1).count == 9)
        #expect(Point(5, 5).extremeNeighbors(size: 2).count == 25)
        #expect(Point(0, 0).extremeNeighbors(size: 1).count == 4)
    }

    @Test func extremeNeighbors_maxIsInclusive() {
        let neighbours = Point(5, 5).extremeNeighbors(max: Point(5, 5), size: 1)
        #expect(neighbours == [Point(4, 4), Point(5, 4), Point(4, 5), Point(5, 5)])
    }

    @Test func adjacentOffsets() {
        #expect(Point.adjacent.count == 8)
        #expect(!Point.adjacent.contains(.zero))
    }

    @Test func position_relativeToOrigin() {
        #expect(Point(3, 2).position(from: Point(2, 2)) == .r)
        #expect(Point(1, 1).position(from: Point(2, 2)) == .tl)
        #expect(Point(2, 2).position(from: Point(2, 2)) == .m)
        #expect(Point(9, 9).position(from: Point(2, 2)) == nil)
    }

    @Test func positionPoints() {
        #expect(Position.t.point == Point(0, -1))
        #expect(Position.br.point == Point(1, 1))
        #expect(Position.m.point == .zero)
    }

    // MARK: direction between points

    @Test func directionTo() {
        #expect(Point(0, 0).directionTo(Point(5, 0)) == .right)
        #expect(Point(5, 0).directionTo(Point(0, 0)) == .left)
        #expect(Point(0, 0).directionTo(Point(0, 5)) == .down)
        #expect(Point(0, 5).directionTo(Point(0, 0)) == .up)
    }

    @Test func directionFrom() {
        #expect(Point(5, 0).direction(from: Point(0, 0)) == .right)
        #expect(Point(0, 0).direction(from: Point(5, 0)) == .left)
        #expect(Point(0, 5).direction(from: Point(0, 0)) == .down)
        #expect(Point(0, 0).direction(from: Point(0, 5)) == .up)
    }

    // MARK: angle

    @Test func angle_isClockwiseFromUp() {
        let origin = Point(5, 5)
        #expect(origin.angle(to: Point(5, 0)) == 0)
        #expect(abs(origin.angle(to: Point(9, 5)) - .pi / 2) < 1e-9)
        #expect(abs(origin.angle(to: Point(5, 9)) - .pi) < 1e-9)
        #expect(abs(origin.angle(to: Point(0, 5)) - 3 * .pi / 2) < 1e-9)
        #expect(abs(origin.angle(to: Point(0, 0)) - 7 * .pi / 4) < 1e-9)
    }

    // MARK: ordering

    @Test func comparison_requiresBothAxes() {
        #expect(Point(1, 1) < Point(2, 2))
        #expect(Point(2, 2) > Point(1, 1))
        #expect(Point(1, 1) <= Point(1, 2))
        #expect(Point(2, 2) >= Point(2, 1))
    }

    @Test func comparison_isPartial() {
        let a = Point(1, 5)
        let b = Point(2, 3)
        #expect(!(a < b))
        #expect(!(a > b))
        #expect(a != b)
    }

    // MARK: rotation

    @Test func rotateLeft_byAngle() {
        let p = Point(10, 4)
        #expect(p.rotateLeft(angle: 90) == Point(-4, 10))
        #expect(p.rotateLeft(angle: 180) == Point(-10, -4))
        #expect(p.rotateLeft(angle: 270) == Point(4, -10))
        #expect(p.rotateLeft(angle: 0) == p)
        #expect(p.rotateLeft(angle: 360) == p)
    }

    @Test func rotateRight_byAngle() {
        let p = Point(10, 4)
        #expect(p.rotateRight(angle: 90) == Point(4, -10))
        #expect(p.rotateRight(angle: 180) == Point(-10, -4))
        #expect(p.rotateRight(angle: 270) == Point(-4, 10))
    }

    @Test func rotateByTimes_matchesRotateByAngle() {
        let p = Point(10, 4)
        for times in 1...3 {
            #expect(p.rotateLeft(times: times) == p.rotateLeft(angle: times * 90))
            #expect(p.rotateRight(times: times) == p.rotateRight(angle: times * 90))
        }
        #expect(p.rotateLeft(times: 0) == p)
        #expect(p.rotateRight(times: 4) == p)
    }

    @Test func rotateLeftThenRight_isIdentity() {
        let p = Point(7, -3)
        #expect(p.rotateLeft(angle: 90).rotateRight(angle: 90) == p)
    }

    // MARK: lines

    @Test func slopeAndIntercept() {
        let slope = Point.slope(p1: Point(0, 1), p2: Point(2, 5))
        #expect(slope == 2)
        #expect(Point.yIntercept(p1: Point(0, 1), slope: slope) == 1)
        #expect(Point.slope(p1: Point(1, 1), p2: Point(1, 5)).isInfinite)
    }

    @Test func lineIntersect() throws {
        let crossing = try #require(Point.lineIntersect(m1: 1, b1: 0, m2: -1, b2: 4))
        #expect(crossing.0 == 2)
        #expect(crossing.1 == 2)
        #expect(Point.lineIntersect(m1: 1, b1: 0, m2: 1, b2: 5) == nil)
    }

    @Test func intersectionOfLines() throws {
        let crossing = try #require(Point.intersectionOfLines(a1: Point(1, 1), a2: Point(3, 3), b1: Point(1, 3), b2: Point(3, 1)))
        #expect(crossing.0 == 2)
        #expect(crossing.1 == 2)
        #expect(Point.intersectionOfLines(a1: Point(0, 0), a2: Point(1, 1), b1: Point(0, 1), b2: Point(1, 2)) == nil)
    }
}
