import StandardLibraries
import Testing

struct BreadthFirstSearchTests {

    // MARK: shortestDistance

    @Test func shortestDistance_findsFewestSteps() {
        let steps = BreadthFirstSearch.shortestDistance(from: 1, isGoal: { $0 == 10 }) { [$0 + 1, $0 * 2] }
        // 1 -> 2 -> 4 -> 5 -> 10
        #expect(steps == 4)
    }

    @Test func shortestDistance_startIsGoalIsZero() {
        let steps = BreadthFirstSearch.shortestDistance(from: 5, isGoal: { $0 == 5 }) { [$0 + 1] }
        #expect(steps == 0)
    }

    @Test func shortestDistance_unreachableReturnsNil() {
        // Only even numbers can be reached, so 7 never is. The bound keeps the search finite.
        let steps = BreadthFirstSearch.shortestDistance(from: 0, isGoal: { $0 == 7 }) { $0 < 20 ? [$0 + 2] : [] }
        #expect(steps == nil)
    }

    @Test func shortestDistance_worksOnPointsInAMaze() {
        let maze = [
            "S.#.",
            ".##.",
            "...E",
        ].map(Array.init)
        let bounds = Point(maze[0].count, maze.count)   // exclusive upper bound

        let steps = BreadthFirstSearch.shortestDistance(from: Point.zero, isGoal: { maze[$0.y][$0.x] == "E" }) { point in
            point.cardinalNeighbors(max: bounds).filter { maze[$0.y][$0.x] != "#" }
        }
        #expect(steps == 5)
    }

    // MARK: distances

    @Test func distances_listsEveryReachableState() {
        // A simple chain 0 - 1 - 2 - 3 with a loop back to 0.
        let graph = [0: [1], 1: [2], 2: [3], 3: [0]]
        let distances = BreadthFirstSearch.distances(from: 0) { graph[$0, default: []] }
        #expect(distances == [0: 0, 1: 1, 2: 2, 3: 3])
    }

    @Test func distances_usesShortestRouteWhenSeveralExist() {
        let graph = [0: [1, 2], 1: [3], 2: [3], 3: [4]]
        let distances = BreadthFirstSearch.distances(from: 0) { graph[$0, default: []] }
        #expect(distances[3] == 2)
        #expect(distances[4] == 3)
    }

    @Test func distances_respectsMaxDistance() {
        let graph = [0: [1], 1: [2], 2: [3]]
        let distances = BreadthFirstSearch.distances(from: 0, maxDistance: 2) { graph[$0, default: []] }
        #expect(distances == [0: 0, 1: 1, 2: 2])
    }

    // MARK: reachable

    @Test func reachable_returnsConnectedGroupIncludingStart() {
        let graph = [0: [1], 1: [0, 2], 2: [1], 5: [6], 6: [5]]
        #expect(BreadthFirstSearch.reachable(from: 0) { graph[$0, default: []] } == [0, 1, 2])
        #expect(BreadthFirstSearch.reachable(from: 5) { graph[$0, default: []] } == [5, 6])
    }
}
