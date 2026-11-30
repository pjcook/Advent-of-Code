import StandardLibraries
import Testing

struct VectorCardinalNeighbourTests {

    @Test func test_cardinalNeighbour_atZero() async throws {
        let vector = Vector(x: 0, y: 0, z: 0)
        let neighbours = vector.cardinalNeighbours()
        let expectedResult: Set<Vector> = [
            Vector(x: 0, y: 1, z: 0),
            Vector(x: 1, y: 0, z: 0),
            Vector(x: 0, y: 0, z: 1),
        ]
        #expect(neighbours == expectedResult)
    }

    @Test func test_cardinalNeighbour_noNegativeNeighbours() async throws {
        let vector = Vector(x: 1, y: 1, z: 1)
        let neighbours = vector.cardinalNeighbours()
        let expectedResult: Set<Vector> = [
            Vector(x: 0, y: 1, z: 1),
            Vector(x: 1, y: 0, z: 1),
            Vector(x: 1, y: 1, z: 0),
            Vector(x: 1, y: 2, z: 1),
            Vector(x: 2, y: 1, z: 1),
            Vector(x: 1, y: 1, z: 2),
        ]
        #expect(neighbours == expectedResult)
    }

    @Test func test_cardinalNeighbour_atMax() async throws {
        let vector = Vector(x: 1, y: 1, z: 1)
        let neighbours = vector.cardinalNeighbours(max: Vector(2,2,2))
        let expectedResult: Set<Vector> = [
            Vector(x: 0, y: 1, z: 1),
            Vector(x: 1, y: 0, z: 1),
            Vector(x: 1, y: 1, z: 0),
        ]
        #expect(neighbours == expectedResult)
    }

    @Test func test_cardinalNeighbour_allowNegative() async throws {
        let vector = Vector(x: 0, y: 0, z: 0)
        let neighbours = vector.cardinalNeighbours(true)
        let expectedResult: Set<Vector> = [
            Vector(x: 0, y: 1, z: 0),
            Vector(x: 0, y: -1, z: 0),
            Vector(x: -1, y: 0, z: 0),
            Vector(x: 1, y: 0, z: 0),
            Vector(x: 0, y: 0, z: 1),
            Vector(x: 0, y: 0, z: -1),
        ]
        #expect(neighbours == expectedResult)
    }

    @Test func test_cardinalNeighbour_allowNegativeWithMax() async throws {
        let vector = Vector(x: 0, y: 0, z: 0)
        let neighbours = vector.cardinalNeighbours(true, max: Vector(1,1,1))
        let expectedResult: Set<Vector> = [
            Vector(x: 0, y: -1, z: 0),
            Vector(x: -1, y: 0, z: 0),
            Vector(x: 0, y: 0, z: -1),
        ]
        #expect(neighbours == expectedResult)
    }

    @Test func test_cardinalNeighbour_atMaxOnXAxisOnly() async throws {
        let vector = Vector(x: 1, y: 0, z: 0)
        let neighbours = vector.cardinalNeighbours(max: Vector(2,5,5))
        let expectedResult: Set<Vector> = [
            Vector(x: 0, y: 0, z: 0),
            Vector(x: 1, y: 1, z: 0),
            Vector(x: 1, y: 0, z: 1),
        ]
        #expect(neighbours == expectedResult)
    }

    @Test func test_cardinalNeighbour_atMaxOnYAxisOnly() async throws {
        let vector = Vector(x: 0, y: 1, z: 0)
        let neighbours = vector.cardinalNeighbours(max: Vector(5,2,5))
        let expectedResult: Set<Vector> = [
            Vector(x: 0, y: 0, z: 0),
            Vector(x: 1, y: 1, z: 0),
            Vector(x: 0, y: 1, z: 1),
        ]
        #expect(neighbours == expectedResult)
    }

    @Test func test_cardinalNeighbour_atMaxOnZAxisOnly() async throws {
        let vector = Vector(x: 0, y: 0, z: 1)
        let neighbours = vector.cardinalNeighbours(max: Vector(5,5,2))
        let expectedResult: Set<Vector> = [
            Vector(x: 0, y: 0, z: 0),
            Vector(x: 1, y: 0, z: 1),
            Vector(x: 0, y: 1, z: 1),
        ]
        #expect(neighbours == expectedResult)
    }

    @Test func test_cardinalNeighbour_maxIsExclusive() async throws {
        let vector = Vector(x: 1, y: 1, z: 1)
        let neighbours = vector.cardinalNeighbours(max: Vector(2,3,3))
        let expectedResult: Set<Vector> = [
            Vector(x: 0, y: 1, z: 1),
            Vector(x: 1, y: 0, z: 1),
            Vector(x: 1, y: 1, z: 0),
            Vector(x: 1, y: 2, z: 1),
            Vector(x: 1, y: 1, z: 2),
        ]
        #expect(neighbours == expectedResult)
        #expect(!neighbours.contains(Vector(x: 2, y: 1, z: 1)))
    }

    @Test func test_cardinalNeighbour_atZeroWithMaxOfOne() async throws {
        let vector = Vector(x: 0, y: 0, z: 0)
        let neighbours = vector.cardinalNeighbours(max: Vector(1,1,1))
        #expect(neighbours.isEmpty)
    }
}
