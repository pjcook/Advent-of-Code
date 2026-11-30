import StandardLibraries
import Testing

struct VectorAdditionsTests {

    // MARK: construction and arithmetic

    @Test func initializers_agree() {
        #expect(Vector(1, 2, 3) == Vector(x: 1, y: 2, z: 3))
        #expect(Vector(["1", "-2", "3"]) == Vector(1, -2, 3))
    }

    @Test func arithmetic() {
        let a = Vector(1, 2, 3)
        let b = Vector(4, 5, 6)
        #expect(a + b == Vector(5, 7, 9))
        #expect(b - a == Vector(3, 3, 3))
        #expect(a * b == Vector(4, 10, 18))
        #expect(a * 2 == Vector(2, 4, 6))
        #expect(2 * a == Vector(2, 4, 6))
    }

    @Test func description() {
        #expect(Vector(1, 2, 3).description == "(1,2,3)")
    }

    // MARK: ordering

    @Test func ordering_isByDistanceFromOrigin() {
        #expect(Vector(1, 0, 0) < Vector(2, 0, 0))
        #expect(Vector(0, 0, 3) > Vector(0, 2, 0))
        #expect(Vector(3, 0, 0) <= Vector(0, 3, 0))
        #expect(Vector(3, 0, 0) >= Vector(0, 3, 0))
    }

    @Test func ordering_tiesAreNotEqual() {
        let a = Vector(3, 0, 0)
        let b = Vector(0, 3, 0)
        #expect(!(a < b))
        #expect(!(a > b))
        #expect(a != b)
    }

    @Test func sorted_ordersByDistance() {
        let sorted = [Vector(3, 0, 0), Vector(1, 0, 0), Vector(2, 0, 0)].sorted()
        #expect(sorted == [Vector(1, 0, 0), Vector(2, 0, 0), Vector(3, 0, 0)])
    }

    // MARK: neighbours and distance

    @Test func adjacentOffsets() {
        #expect(Vector.adjacent.count == 26)
        #expect(!Vector.adjacent.contains(.zero))
    }

    @Test func cardinalNeighbourOffsets() {
        #expect(Vector.cardinalNeighbours.count == 6)
        #expect(Vector.Direction.all.count == 6)
    }

    @Test func distances() {
        #expect(Vector(0, 0, 0).manhattanDistance(to: Vector(1, -2, 3)) == 6)
        #expect(Vector(0, 0, 0).distance(to: Vector(2, 3, 6)) == 7)
    }

    // MARK: minMax

    @Test func minMax_ofVectors() {
        let (min, max) = [Vector(1, 5, 3), Vector(4, 2, 9)].minMax()
        #expect(min == Vector(1, 2, 3))
        #expect(max == Vector(4, 5, 9))
    }

    @Test func minMax_ofPoints_doesNotIncludeOrigin() {
        let (min, max) = [Point(2, 3), Point(5, 1)].minMax()
        #expect(min == Point(2, 1))
        #expect(max == Point(5, 3))
    }

    // MARK: rotation

    @Test func rotateX_quarterTurns() {
        #expect(Vector(0, 1, 0).rotateX() == Vector(0, 0, 1))
        #expect(Vector(0, 0, 1).rotateX() == Vector(0, -1, 0))
        #expect(Vector(5, 0, 0).rotateX() == Vector(5, 0, 0))
    }

    @Test func rotateY_quarterTurns() {
        #expect(Vector(1, 0, 0).rotateY() == Vector(0, 0, -1))
        #expect(Vector(0, 0, 1).rotateY() == Vector(1, 0, 0))
        #expect(Vector(0, 5, 0).rotateY() == Vector(0, 5, 0))
    }

    @Test func rotateZ_quarterTurns() {
        #expect(Vector(1, 0, 0).rotateZ() == Vector(0, -1, 0))
        #expect(Vector(0, 1, 0).rotateZ() == Vector(1, 0, 0))
        #expect(Vector(0, 0, 5).rotateZ() == Vector(0, 0, 5))
    }

    @Test func fourRotations_returnTheOriginal() {
        for vector in [Vector(1, 2, 3), Vector(-4, 5, -6), Vector(0, 0, 0), Vector(7, 0, -1)] {
            #expect(vector.rotateX().rotateX().rotateX().rotateX() == vector)
            #expect(vector.rotateY().rotateY().rotateY().rotateY() == vector)
            #expect(vector.rotateZ().rotateZ().rotateZ().rotateZ() == vector)
        }
    }

    @Test func rotations_preserveLength() {
        let vector = Vector(1, -2, 3)
        let origin = Vector.zero
        for rotated in [vector.rotateX(), vector.rotateY(), vector.rotateZ()] {
            #expect(rotated.manhattanDistance(to: origin) == vector.manhattanDistance(to: origin))
            #expect(rotated.distance(to: origin) == vector.distance(to: origin))
        }
    }

    @Test func combinedRotations_reachAll24Orientations() {
        var seen: Set<Vector> = [Vector(1, 2, 3)]
        var frontier = [Vector(1, 2, 3)]
        while let current = frontier.popLast() {
            for next in [current.rotateX(), current.rotateY(), current.rotateZ()] where !seen.contains(next) {
                seen.insert(next)
                frontier.append(next)
            }
        }
        #expect(seen.count == 24)
    }
}
