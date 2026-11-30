import Foundation
import StandardLibraries
import Testing

struct DirectionEnumTests {
    @Test func points() {
        #expect(Direction.up.point == Point(0, -1))
        #expect(Direction.down.point == Point(0, 1))
        #expect(Direction.left.point == Point(-1, 0))
        #expect(Direction.right.point == Point(1, 0))
    }

    @Test func opposite_andInverse() {
        for direction in Direction.allCases {
            #expect(direction.opposite.opposite == direction)
            #expect(direction.inverse == direction.opposite)
            #expect(direction.point + direction.opposite.point == .zero)
        }
    }

    @Test func rotateLeftAndRight_areInverses() {
        for direction in Direction.allCases {
            #expect(direction.rotateLeft().rotateRight() == direction)
            #expect(direction.rotateRight().rotateLeft() == direction)
            #expect(direction.rotateLeft().rotateLeft() == direction.opposite)
        }
    }

    @Test func rotateRight_fromUpGoesRight() {
        #expect(Direction.up.rotateRight() == .right)
        #expect(Direction.right.rotateRight() == .down)
        #expect(Direction.down.rotateRight() == .left)
        #expect(Direction.left.rotateRight() == .up)
    }

    @Test func emptyEdge_isTheLeftTurn() {
        for direction in Direction.allCases {
            #expect(direction.emptyEdge == direction.rotateLeft())
        }
    }
}
