import StandardLibraries
import Testing

struct GridTests {

    private func makeGrid() -> Grid<String> {
        Grid(["#.#",
              "..."])
    }

    /// A maze with exactly one shortest route from (0,0) to (2,2), straight down the middle column.
    private func makeMaze() -> Grid<String> {
        Grid(["..#",
              "#.#",
              "#.."])
    }

    // MARK: shape and access

    @Test func shape() {
        let grid = makeGrid()
        #expect(grid.columns == 3)
        #expect(grid.rows == 2)
        #expect(grid.bottomRight == Point(3, 2))
        #expect(grid.items.count == 6)
    }

    @Test func subscripts_readByCoordinatesAndPoint() {
        let grid = makeGrid()
        #expect(grid[0, 0] == "#")
        #expect(grid[1, 0] == ".")
        #expect(grid[Point(2, 0)] == "#")
        #expect(grid[Point(0, 1)] == ".")
    }

    @Test func subscripts_canWrite() {
        var grid = makeGrid()
        grid[0, 0] = "@"
        grid[Point(2, 1)] = "$"
        #expect(grid[0, 0] == "@")
        #expect(grid.row(at: 1) == [".", ".", "$"])
    }

    @Test func pointAndIndex_areInverses() {
        let grid = makeGrid()
        #expect(grid.point(for: 4) == Point(1, 1))
        #expect(grid.index(for: Point(1, 1)) == 4)
        for index in 0..<grid.items.count {
            #expect(grid.index(for: grid.point(for: index)) == index)
        }
    }

    @Test func rowAndColumn() {
        let grid = makeGrid()
        #expect(grid.row(at: 0) == ["#", ".", "#"])
        #expect(grid.column(at: 0) == ["#", "."])
        #expect(grid.column(at: 1) == [".", "."])
    }

    // MARK: searching

    @Test func pointsForValue_areInReadingOrder() {
        let grid = makeGrid()
        #expect(grid.points(for: "#") == [Point(0, 0), Point(2, 0)])
        #expect(grid.points(for: "z").isEmpty)
    }

    @Test func pointsForValues() {
        let grid = makeGrid()
        #expect(grid.points(for: ["#", "."]).count == 6)
        #expect(grid.points(for: ["#"]) == [Point(0, 0), Point(2, 0)])
    }

    @Test func pointForValue_isFirstMatchOrNil() {
        let grid = makeGrid()
        #expect(grid.point(for: "." as String) == Point(1, 0))
        #expect(grid.point(for: "z" as String) == nil)
    }

    @Test func pointsDictionary() {
        let grid = makeGrid()
        let points = grid.points
        #expect(points.count == 6)
        #expect(points[Point(0, 0)] == "#")
        #expect(points[Point(1, 1)] == ".")
    }

    // MARK: initialisers

    @Test func initFromColumnsAndItems() {
        let grid = Grid(columns: 2, items: [1, 2, 3, 4])
        #expect(grid.rows == 2)
        #expect(grid[1, 0] == 2)
        #expect(grid[0, 1] == 3)
    }

    @Test func initFromStrings() {
        let grid: Grid<String> = Grid(["ab", "cd"])
        #expect(grid[1, 0] == "b")
        #expect(grid[0, 1] == "c")
    }

    @Test func initFromStrings_asNestedArrays() {
        let grid: Grid<[String]> = Grid(["ab", "cd"])
        #expect(grid.columns == 2)
        #expect(grid[1, 1] == ["d"])
    }

    @Test func initFromDigits() {
        let grid: Grid<Int> = Grid(["12", "34"])
        #expect(grid[1, 1] == 4)
        #expect(grid.items == [1, 2, 3, 4])
    }

    @Test func initWithSize_padsAndTrimsLines() {
        let grid: Grid<String> = Grid(["ab", "cdefg"], size: Point(4, 2))
        #expect(grid.columns == 4)
        #expect(grid.rows == 2)
        #expect(grid.row(at: 0) == ["a", "b", " ", " "])
        #expect(grid.row(at: 1) == ["c", "d", "e", "f"])
    }

    @Test func initWithFill() {
        let grid = Grid(size: Point(3, 2), fill: ".")
        #expect(grid.columns == 3)
        #expect(grid.rows == 2)
        #expect(Set(grid.items) == ["."])
    }

    // MARK: equality

    @Test func equality_comparesCells() {
        #expect(makeGrid() == makeGrid())
        var changed = makeGrid()
        changed[0, 0] = "."
        #expect(changed != makeGrid())
    }

    @Test func hashable_worksInSets() {
        let grids: Set<Grid<String>> = [makeGrid(), makeGrid(), makeMaze()]
        #expect(grids.count == 2)
    }

    // MARK: transformations

    @Test func rotateCounterClockwise_oddSize() {
        let grid: Grid<String> = Grid(["abc", "def", "ghi"])
        let expected: Grid<String> = Grid(["cfi", "beh", "adg"])
        #expect(grid.rotateCounterClockwise() == expected)
    }

    @Test func rotateCounterClockwise_evenSize() {
        let grid: Grid<String> = Grid(["abcd", "efgh", "ijkl", "mnop"])
        let expected: Grid<String> = Grid(["dhlp", "cgko", "bfjn", "aeim"])
        #expect(grid.rotateCounterClockwise() == expected)
    }

    @Test func rotateCounterClockwise_fourTimesIsTheOriginal() {
        let grid: Grid<String> = Grid(["abcd", "efgh", "ijkl", "mnop"])
        let rotated = grid.rotateCounterClockwise().rotateCounterClockwise().rotateCounterClockwise().rotateCounterClockwise()
        #expect(rotated == grid)
    }

    @Test func rotateCounterClockwise_doesNotChangeTheOriginal() {
        let grid: Grid<String> = Grid(["ab", "cd"])
        _ = grid.rotateCounterClockwise()
        #expect(grid == Grid<String>(["ab", "cd"]))
    }

    @Test func flipVertically_reversesRows() {
        let odd: Grid<String> = Grid(["abc", "def", "ghi"])
        #expect(odd.flipVertically() == Grid<String>(["ghi", "def", "abc"]))

        let even: Grid<String> = Grid(["abcd", "efgh", "ijkl", "mnop"])
        #expect(even.flipVertically() == Grid<String>(["mnop", "ijkl", "efgh", "abcd"]))
    }

    @Test func flipVertically_twiceIsTheOriginal() {
        let grid: Grid<String> = Grid(["abcd", "efgh", "ijkl", "mnop"])
        #expect(grid.flipVertically().flipVertically() == grid)
    }

    // MARK: path finding on text grids

    @Test func routeTo_findsTheShortestRoute() {
        let route = makeMaze().routeTo(start: Point(0, 0), end: Point(2, 2), emptyBlocks: ["."])
        #expect(route == [Point(1, 0), Point(1, 1), Point(1, 2), Point(2, 2)])
    }

    @Test func routeTo_isEmptyWhenThereIsNoRoute() {
        let blocked: Grid<String> = Grid(["..#",
                                          "###",
                                          "..."])
        #expect(blocked.routeTo(start: Point(0, 0), end: Point(2, 2), emptyBlocks: ["."]).isEmpty)
    }

    @Test func routeTo_isEmptyWhenStartIsEnd() {
        #expect(makeMaze().routeTo(start: Point(0, 0), end: Point(0, 0), emptyBlocks: ["."]).isEmpty)
    }

    @Test func dijkstra_withCanEnter_countsSteps() {
        let maze = makeMaze()
        let cost = maze.dijkstra(start: Point(0, 0), end: Point(2, 2), calculateScore: { _ in 1 }, canEnter: { maze[$0] == "." })
        #expect(cost == 4)
    }

    @Test func dijkstra_withCanEnter_usesTheScore() {
        let maze = makeMaze()
        let cost = maze.dijkstra(start: Point(0, 0), end: Point(2, 2), calculateScore: { _ in 3 }, canEnter: { maze[$0] == "." })
        #expect(cost == 12)
    }

    @Test func dijkstra_withCanEnter_isMinusOneWhenUnreachable() {
        let blocked: Grid<String> = Grid(["..#",
                                          "###",
                                          "..."])
        let cost = blocked.dijkstra(start: Point(0, 0), end: Point(2, 2), calculateScore: { _ in 1 }, canEnter: { blocked[$0] == "." })
        #expect(cost == -1)
    }

    @Test func dijkstra_withMaxPoint_limitsTheSearchArea() {
        let maze = makeMaze()
        // Cutting the area to the top two rows makes the bottom-right unreachable.
        let cost = maze.dijkstra(start: Point(0, 0), end: Point(2, 2), maxPoint: Point(3, 2), calculateScore: { _ in 1 }, canEnter: { maze[$0] == "." })
        #expect(cost == -1)
    }

    @Test func dijkstra_withNextOptions_canRestrictMoves() {
        let maze = makeMaze()
        // Only allow moving down or right. The options aren't bounds checked, so `canEnter` has to be.
        let cost = maze.dijkstra(
            start: Point(0, 0),
            end: Point(2, 2),
            calculateScore: { _ in 1 },
            canEnter: { $0.isValid(max: maze.bottomRight) && maze[$0] == "." },
            nextOptions: { _, current in [current.right(), current.down()] }
        )
        #expect(cost == 4)
    }

    @Test func dijkstra_withPreviousPoint_canPenaliseTurns() {
        let maze: Grid<String> = Grid(["...",
                                       "...",
                                       "..."])
        // Every step costs 1, plus 10 when the direction changes.
        let cost = maze.dijkstra(start: Point(0, 0), end: Point(2, 2), maxPoint: Point(3, 3)) { previous, current, next in
            guard let previous else { return 1 }
            let before = Point(current.x - previous.x, current.y - previous.y)
            let after = Point(next.x - current.x, next.y - current.y)
            return before == after ? 1 : 11
        }
        // The route has to turn at least once: 4 steps plus one turn penalty.
        #expect(cost == 14)
    }

    @Test func dijkstraPath_returnsTheRouteAndCosts() {
        let maze = makeMaze()
        let (path, costs) = maze.dijkstraPath(start: Point(0, 0), end: Point(2, 2), calculateScore: { _ in 1 }, canEnter: { maze[$0] == "." })
        #expect(path == [Point(0, 0), Point(1, 0), Point(1, 1), Point(1, 2), Point(2, 2)])
        #expect(costs[Point(2, 2)] == 4)
        #expect(costs[Point(0, 0)] == 0)
    }

    @Test func dijkstraPath_whenUnreachable_isJustTheEnd() {
        let blocked: Grid<String> = Grid(["..#",
                                          "###",
                                          "..."])
        let (path, costs) = blocked.dijkstraPath(start: Point(0, 0), end: Point(2, 2), calculateScore: { _ in 1 }, canEnter: { blocked[$0] == "." })
        #expect(path == [Point(2, 2)])
        #expect(costs[Point(2, 2)] == nil)
    }

    @Test func aStar_onTextGrid() {
        let maze = makeMaze()
        #expect(maze.aStar(start: Point(0, 0), end: Point(2, 2), calculateScore: { maze[$0] == "." ? 1 : 1_000 }) == 4)
    }

    // MARK: path finding on number grids

    @Test func dijkstra_onNumberGrid_usesEnteringCosts() {
        let risk: Grid<Int> = Grid(["119",
                                    "191",
                                    "111"])
        #expect(risk.dijkstra(start: Point(0, 0), end: Point(2, 2), calculateScore: { risk[$0] }) == 4)
    }

    @Test func dijkstra_onNumberGrid_startIsFree() {
        let risk: Grid<Int> = Grid(["91",
                                    "11"])
        #expect(risk.dijkstra(start: Point(0, 0), end: Point(1, 1), calculateScore: { risk[$0] }) == 2)
    }

    @Test func dijkstra_onNumberGrid_withMaxPoint() {
        let risk: Grid<Int> = Grid(["119",
                                    "191",
                                    "111"])
        let cost = risk.dijkstra(start: Point(0, 0), end: Point(2, 0), maxPoint: Point(3, 1), calculateScore: { risk[$0] })
        #expect(cost == 10)
    }

    @Test func dijkstra_onNumberGrid_unreachableEndIsMinusOne() {
        let risk: Grid<Int> = Grid(["11", "11"])
        // The end lies outside the allowed area, so it is never reached.
        #expect(risk.dijkstra(start: Point(0, 0), end: Point(1, 1), maxPoint: Point(2, 1), calculateScore: { risk[$0] }) == -1)
    }

    @Test func aStar_onNumberGrid() {
        let risk: Grid<Int> = Grid(["119",
                                    "191",
                                    "111"])
        #expect(risk.aStar(start: Point(0, 0), end: Point(2, 2), calculateScore: { risk[$0] }) == 4)
    }

    // MARK: MazeRunner

    @Test func mazeRunner_isHashable() {
        let a = MazeRunner(point: Point(1, 1), direction: .up)
        let b = MazeRunner(point: Point(1, 1), direction: .up)
        let c = MazeRunner(point: Point(1, 1), direction: .down)
        #expect(a == b)
        #expect(a != c)
        #expect(Set([a, b, c]).count == 2)
    }
}
