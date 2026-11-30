import StandardLibraries
import Testing

struct RingTests {
    @Test func next_cyclesThroughValues() {
        let ring = Ring(["left", "straight", "right"])
        let values = (0..<7).compactMap { _ in ring.next() }
        #expect(values == ["left", "straight", "right", "left", "straight", "right", "left"])
    }

    @Test func next_singleValueRepeats() {
        let ring = Ring([42])
        #expect(ring.next() == 42)
        #expect(ring.next() == 42)
    }

    @Test func next_emptyRingReturnsNil() {
        let ring = Ring<Int>([])
        #expect(ring.next() == nil)
    }

    @Test func equality_ignoresPosition() {
        let a = Ring([1, 2, 3])
        let b = Ring([1, 2, 3])
        _ = a.next()
        #expect(a == b)
        #expect(a != Ring([1, 2]))
    }
}
