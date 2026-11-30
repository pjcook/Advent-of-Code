import Foundation
import StandardLibraries
import Testing

struct CompassDirectionTests {
    @Test func points_useScreenCoordinates() {
        #expect(CompassDirection.n.point == Point(0, -1))
        #expect(CompassDirection.s.point == Point(0, 1))
        #expect(CompassDirection.e.point == Point(1, 0))
        #expect(CompassDirection.w.point == Point(-1, 0))
    }

    @Test func rotation() {
        #expect(CompassDirection.n.rotateRight() == .e)
        #expect(CompassDirection.n.rotateLeft() == .w)
        #expect(CompassDirection.e.rotateRight() == .s)
        #expect(CompassDirection.w.rotateRight() == .n)
    }

    @Test func rotateByTimes() {
        #expect(CompassDirection.n.rotateRight(times: 5) == .e)
        #expect(CompassDirection.n.rotateLeft(times: 1) == .w)
        #expect(CompassDirection.n.rotateLeft(times: 5) == .w)
        #expect(CompassDirection.n.rotateRight(times: 4) == .n)
        #expect(CompassDirection.e.rotateLeft(times: 0) == .e)
    }

    @Test func opposite() {
        #expect(CompassDirection.n.opposite == .s)
        #expect(CompassDirection.e.opposite == .w)
    }
}
