import StandardLibraries
import Testing

struct FollowEdgeTests {

    @Test func square_visitsEveryTileAndTurnsAtEachCorner() {
        let square = [Point(0, 0), Point(1, 0), Point(0, 1), Point(1, 1)]
        var turns = 0
        let edge = followEdge(from: Point(0, 0), with: .right, tiles: square) { turns += 1 }
        #expect(edge == Set(square))
        #expect(turns == 4)
    }

    @Test func singleTile_turnsFourTimes() {
        var turns = 0
        let edge = followEdge(from: Point(3, 3), with: .right, tiles: [Point(3, 3)]) { turns += 1 }
        #expect(edge == [Point(3, 3)])
        #expect(turns == 4)
    }

    @Test func changedDirectionCallbackIsOptional() {
        let edge = followEdge(from: Point(0, 0), with: .right, tiles: [Point(0, 0), Point(1, 0)], changedDirection: nil)
        #expect(edge == [Point(0, 0), Point(1, 0)])
    }

    @Test func straightLine_turnsAtBothEnds() {
        let line = [Point(0, 0), Point(1, 0), Point(2, 0)]
        var turns = 0
        let edge = followEdge(from: Point(0, 0), with: .right, tiles: line) { turns += 1 }
        #expect(edge == Set(line))
        #expect(turns == 4)
    }

    @Test func lShape_turnsSixTimes() {
        // X.
        // XX
        let tiles = [Point(0, 0), Point(0, 1), Point(1, 1)]
        var turns = 0
        let edge = followEdge(from: Point(0, 0), with: .right, tiles: tiles) { turns += 1 }
        #expect(edge == Set(tiles))
        #expect(turns == 6)
    }
}
