import StandardLibraries
import Testing

struct DirectionArrowsTests {

    @Test(arguments: [
        ("^", Direction.up), ("v", .down), ("<", .left), (">", .right),
        ("U", .up), ("D", .down), ("L", .left), ("R", .right),
    ] as [(Character, Direction)])
    func initArrow_mapsKnownCharacters(arrow: Character, expected: Direction) {
        #expect(Direction(arrow: arrow) == expected)
    }

    @Test(arguments: ["x", "\n", " ", "u"] as [Character])
    func initArrow_returnsNilForOtherCharacters(arrow: Character) {
        #expect(Direction(arrow: arrow) == nil)
    }

    @Test func moved_stepsInScreenCoordinates() {
        let origin = Point(2, 2)
        #expect(origin.moved(.up) == Point(2, 1))
        #expect(origin.moved(.down) == Point(2, 3))
        #expect(origin.moved(.left) == Point(1, 2))
        #expect(origin.moved(.right) == Point(3, 2))
    }
}
