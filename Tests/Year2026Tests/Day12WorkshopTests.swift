import XCTest
@testable import Year2026

/// Checks route lengths across the example workshop at a range of expansions.
class Day12WorkshopTests: XCTestCase {
    func test_shortestRoute_example() {
        let workshop = Day12.Workshop(rooms: Day12().parse(Day12Tests.example))

        // Expected values for 0 to 4 expansions were confirmed by searching the fully expanded maps.
        let expected = [40, 222, 1168, 6006, 30520]
        for (expansions, steps) in expected.enumerated() {
            XCTAssertEqual(steps, workshop.shortestRoute(rootID: "T", expansions: expansions), "expansions: \(expansions)")
        }
        XCTAssertEqual(19472200, workshop.shortestRoute(rootID: "T", expansions: 8))
    }

    func test_shortestRoute_unknownRoom() {
        let workshop = Day12.Workshop(rooms: Day12().parse(Day12Tests.example))
        XCTAssertNil(workshop.shortestRoute(rootID: "Z", expansions: 1))
    }
}
