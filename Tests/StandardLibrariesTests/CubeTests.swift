import StandardLibraries
import Testing

struct CubeTests {

    private func cube(_ minX: Int, _ minY: Int, _ minZ: Int, _ maxX: Int, _ maxY: Int, _ maxZ: Int) -> Cube {
        Cube(min: Vector(minX, minY, minZ), max: Vector(maxX, maxY, maxZ))
    }

    // MARK: overlapping

    @Test func overlapping_whenCubesIntersect() {
        #expect(cube(0, 0, 0, 2, 2, 2).overlapping(with: cube(1, 1, 1, 3, 3, 3)))
        #expect(cube(1, 1, 1, 3, 3, 3).overlapping(with: cube(0, 0, 0, 2, 2, 2)))
    }

    @Test func overlapping_whenOneContainsTheOther() {
        #expect(cube(0, 0, 0, 10, 10, 10).overlapping(with: cube(4, 4, 4, 5, 5, 5)))
    }

    @Test func overlapping_whenTouchingAtAFace() {
        #expect(cube(0, 0, 0, 2, 2, 2).overlapping(with: cube(2, 0, 0, 4, 2, 2)))
    }

    @Test func overlapping_isFalseWhenApartOnAnyAxis() {
        let base = cube(0, 0, 0, 2, 2, 2)
        #expect(!base.overlapping(with: cube(3, 0, 0, 5, 2, 2)))
        #expect(!base.overlapping(with: cube(0, 3, 0, 2, 5, 2)))
        #expect(!base.overlapping(with: cube(0, 0, 3, 2, 2, 5)))
        #expect(!base.overlapping(with: cube(-5, 0, 0, -1, 2, 2)))
    }

    // MARK: contains

    @Test func contains_isInclusive() {
        let outer = cube(0, 0, 0, 10, 10, 10)
        #expect(outer.contains(cube(1, 1, 1, 9, 9, 9)))
        #expect(outer.contains(outer))
        #expect(!outer.contains(cube(1, 1, 1, 11, 9, 9)))
        #expect(!cube(1, 1, 1, 9, 9, 9).contains(outer))
    }

    // MARK: area, isEmpty, move

    @Test func area_isWidthTimesHeightTimesDepth() {
        #expect(cube(0, 0, 0, 2, 3, 4).area == 24)
        #expect(cube(-1, -1, -1, 1, 1, 1).area == 8)
    }

    @Test func zero_isEmpty() {
        #expect(Cube.zero.isEmpty)
        #expect(!cube(0, 0, 0, 1, 1, 1).isEmpty)
        #expect(Cube.zero.area == 0)
    }

    @Test func move_shiftsBothCorners() {
        let moved = cube(0, 0, 0, 1, 1, 1).move(Vector(5, 0, -2))
        #expect(moved == cube(5, 0, -2, 6, 1, -1))
    }

    // MARK: dissect

    @Test func dissect_whenOtherPartlyOutside() {
        let a = cube(0, 0, 0, 2, 2, 2)
        let b = cube(1, 1, 1, 3, 3, 3)
        let spares = a.dissect(with: b)

        #expect(spares.count == 7)
        #expect(spares.map(\.area).reduce(0, +) == b.area - 1)
        #expect(spares.allSatisfy { b.contains($0) })
        #expect(spares.allSatisfy { !a.contains($0) })
    }

    @Test func dissect_sparesDoNotOverlapEachOther() {
        let spares = cube(0, 0, 0, 2, 2, 2).dissect(with: cube(1, 1, 1, 3, 3, 3))
        for (index, first) in spares.enumerated() {
            for second in spares[(index + 1)...] {
                // Touching at a face counts as overlapping, so check the shared space has volume.
                let shared = Cube(
                    min: Vector(max(first.min.x, second.min.x), max(first.min.y, second.min.y), max(first.min.z, second.min.z)),
                    max: Vector(min(first.max.x, second.max.x), min(first.max.y, second.max.y), min(first.max.z, second.max.z))
                )
                let hasVolume = shared.max.x > shared.min.x && shared.max.y > shared.min.y && shared.max.z > shared.min.z
                #expect(!hasVolume)
            }
        }
    }

    @Test func dissect_whenOtherSurroundsSelf() {
        let inner = cube(1, 1, 1, 2, 2, 2)
        let outer = cube(0, 0, 0, 3, 3, 3)
        let spares = inner.dissect(with: outer)
        #expect(spares.count == 26)
        #expect(spares.map(\.area).reduce(0, +) == outer.area - inner.area)
    }

    @Test func dissect_whenSelfContainsOther_isEmpty() {
        #expect(cube(0, 0, 0, 10, 10, 10).dissect(with: cube(2, 2, 2, 4, 4, 4)).isEmpty)
    }

    @Test func dissect_whenIdentical_isEmpty() {
        let a = cube(0, 0, 0, 2, 2, 2)
        #expect(a.dissect(with: a).isEmpty)
    }

    @Test func dissect_whenCubesAreApart_isEmpty() {
        #expect(cube(0, 0, 0, 2, 2, 2).dissect(with: cube(5, 5, 5, 8, 8, 8)).isEmpty)
    }
}
