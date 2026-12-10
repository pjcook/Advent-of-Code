import StandardLibraries
import Testing

struct GridDistanceMapTests {

    @Test func distanceMap_measuresWalkingDistanceAroundWalls() {
        let grid = Grid<String>([
            "S.#",
            "..#",
            "#.E",
        ])
        let goal = Point(2, 2)
        let distances = grid.distanceMap(to: goal) { grid[$0] != "#" }

        #expect(distances[grid.index(for: goal)] == 0)
        #expect(distances[grid.index(for: Point(1, 2))] == 1)
        #expect(distances[grid.index(for: Point(1, 1))] == 2)
        #expect(distances[grid.index(for: Point(0, 0))] == 4)
    }

    @Test func distanceMap_leavesBlockedAndUnreachableCellsAtIntMax() {
        let grid = Grid<String>([
            ".#.",
            ".#.",
        ])
        let distances = grid.distanceMap(to: Point(0, 0)) { grid[$0] != "#" }

        #expect(distances[grid.index(for: Point(0, 1))] == 1)
        #expect(distances[grid.index(for: Point(1, 0))] == .max)   // a wall
        #expect(distances[grid.index(for: Point(2, 0))] == .max)   // walled off from the goal
    }

    @Test func distanceMap_doesNotWrapAroundTheEdges() {
        // Index 2 and index 3 are neighbours in the flat array but not on the grid.
        let grid = Grid<String>([
            "..#",
            "#..",
        ])
        let distances = grid.distanceMap(to: Point(2, 0)) { _ in true }
        #expect(distances[grid.index(for: Point(0, 1))] == 3)
    }

    @Test func distanceMap_withGoalOutsideTheGridIsEntirelyUnreachable() {
        let grid = Grid<String>(["..", ".."])
        let distances = grid.distanceMap(to: Point(5, 5)) { _ in true }
        #expect(distances == [Int](repeating: .max, count: 4))
    }
}
