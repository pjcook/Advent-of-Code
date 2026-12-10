import StandardLibraries
import Testing

struct AStarSearchTests {

    @Test func shortestDistance_prefersCheaperRouteOverFewerSteps() {
        // 0 -> 1 directly costs 10, but 0 -> 2 -> 3 -> 1 costs only 3.
        let graph: [Int: [(state: Int, cost: Int)]] = [
            0: [(state: 1, cost: 10), (state: 2, cost: 1)],
            2: [(state: 3, cost: 1)],
            3: [(state: 1, cost: 1)],
        ]
        let cost = AStarSearch.shortestDistance(from: 0, isGoal: { $0 == 1 }) { graph[$0, default: []] }
        #expect(cost == 3)
    }

    @Test func shortestDistance_startIsGoalIsZero() {
        let cost = AStarSearch.shortestDistance(from: 5, isGoal: { $0 == 5 }) { [(state: $0 + 1, cost: 1)] }
        #expect(cost == 0)
    }

    @Test func shortestDistance_unreachableReturnsNil() {
        // Only even numbers can be reached, so 7 never is. The bound keeps the search finite.
        let cost = AStarSearch.shortestDistance(from: 0, isGoal: { $0 == 7 }) { number in
            number < 20 ? [(state: number + 2, cost: 1)] : []
        }
        #expect(cost == nil)
    }

    @Test func shortestDistance_withUnitCostsMatchesBreadthFirstSearch() {
        let weighted = AStarSearch.shortestDistance(from: 1, isGoal: { $0 == 10 }) {
            [(state: $0 + 1, cost: 1), (state: $0 * 2, cost: 1)]
        }
        let unweighted = BreadthFirstSearch.shortestDistance(from: 1, isGoal: { $0 == 10 }) { [$0 + 1, $0 * 2] }
        #expect(weighted == unweighted)
    }

    @Test func shortestDistance_heuristicKeepsTheAnswerButExploresLess() {
        // An open 10x10 area, travelling along the middle row.
        let size = Point(10, 10)
        let start = Point(0, 5)
        let goal = Point(9, 5)

        func search(useHeuristic: Bool) -> (cost: Int?, expanded: Int) {
            var expanded = 0
            let cost = AStarSearch.shortestDistance(
                from: start,
                isGoal: { $0 == goal },
                heuristic: { useHeuristic ? $0.manhattanDistance(to: goal) : 0 }
            ) { point in
                expanded += 1
                return point.cardinalNeighbors(max: size).map { (state: $0, cost: 1) }
            }
            return (cost, expanded)
        }

        let dijkstra = search(useHeuristic: false)
        let aStar = search(useHeuristic: true)
        #expect(dijkstra.cost == 9)
        #expect(aStar.cost == 9)
        #expect(aStar.expanded < dijkstra.expanded)
    }

    @Test func shortestDistance_worksWithPackedSIMDStates() {
        // Two robots on a line of cells 0...5. Every move shifts both left or right, and a robot
        // against the end stays put, like broadcast instructions. They start at 0 and 5.
        typealias State = SIMD4<UInt8>
        let start = State(0, 5, 0, 0)
        let goal = State(0, 2, 0, 0)
        let cost = AStarSearch.shortestDistance(from: start, isGoal: { $0 == goal }) { state in
            var right = state
            var left = state
            for lane in 0..<2 {
                if right[lane] < 5 { right[lane] += 1 }
                if left[lane] > 0 { left[lane] -= 1 }
            }
            return [(state: right, cost: 1), (state: left, cost: 1)]
        }
        // Moving left three times leaves the first robot at 0 and brings the second from 5 to 2.
        #expect(cost == 3)
    }
}
