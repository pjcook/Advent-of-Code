import StandardLibraries
import Testing

struct PointfTests {

    @Test func arithmetic() {
        let a = Pointf(x: 1.5, y: 2)
        let b = Pointf(x: 0.5, y: 1)
        #expect(a + b == Pointf(x: 2, y: 3))
        #expect(a - b == Pointf(x: 1, y: 1))
        #expect(a * b == Pointf(x: 0.75, y: 2))
        #expect(a / b == Pointf(x: 3, y: 2))
        #expect(a * 2 == Pointf(x: 3, y: 4))
    }

    @Test func manhattanDistance_isFromOrigin() {
        #expect(Pointf(x: -1.5, y: 2).manhattanDistance == 3.5)
    }

    @Test func isValid_isExclusiveOfMax() {
        let max = Pointf(x: 2, y: 2)
        #expect(Pointf(x: 1.5, y: 0).isValid(max: max))
        #expect(!Pointf(x: 2, y: 0).isValid(max: max))
        #expect(!Pointf(x: -0.5, y: 0).isValid(max: max))
    }

    @Test func addDirection_northIsPositiveY() {
        #expect(Pointf.zero.add(direction: .n, distance: 2.5) == Pointf(x: 0, y: 2.5))
        #expect(Pointf.zero.add(direction: .s, distance: 2.5) == Pointf(x: 0, y: -2.5))
        #expect(Pointf.zero.add(direction: .e, distance: 1) == Pointf(x: 1, y: 0))
        #expect(Pointf.zero.add(direction: .w, distance: 1) == Pointf(x: -1, y: 0))
    }

    @Test func rotation() {
        let p = Pointf(x: 10, y: 4)
        #expect(p.rotateLeft(angle: 90) == Pointf(x: -4, y: 10))
        #expect(p.rotateRight(angle: 90) == Pointf(x: 4, y: -10))
        #expect(p.rotateLeft(angle: 180) == Pointf(x: -10, y: -4))
        #expect(p.rotateLeft(times: 3) == Pointf(x: 4, y: -10))
        #expect(p.rotateRight(times: 3) == Pointf(x: -4, y: 10))
        #expect(p.rotateLeft(angle: 45) == p)
    }

    @Test func adjacentOffsets() {
        #expect(Pointf.adjacent.count == 8)
        #expect(!Pointf.adjacent.contains(.zero))
    }
}
