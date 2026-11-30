import StandardLibraries
import Testing

struct CollectionAdditionsTests {

    // MARK: extremes

    @Test func extremes_ofComparableElements() {
        let (low, high) = [3, 9, 1, 4].extremes()
        #expect(low == 1)
        #expect(high == 9)
    }

    @Test func extremes_ofSingleElement() {
        let (low, high) = [7].extremes()
        #expect(low == 7)
        #expect(high == 7)
    }

    @Test func extremes_ofStrings() {
        let (low, high) = ["pear", "apple", "zebra"].extremes()
        #expect(low == "apple")
        #expect(high == "zebra")
    }

    @Test func extremes_ofPoints_alwaysIncludesTheOrigin() {
        let (low, high) = [Point(2, 3), Point(5, 1)].extremes()
        #expect(low == Point(0, 0))
        #expect(high == Point(5, 3))
    }

    @Test func extremes_ofPoints_withNegativeValues() {
        let (low, high) = [Point(-2, 1), Point(4, -3)].extremes()
        #expect(low == Point(-2, -3))
        #expect(high == Point(4, 1))
    }

    // MARK: transpose

    @Test func transpose_swapsRowsAndColumns() {
        let rows = [[1, 2, 3],
                    [4, 5, 6]]
        #expect(rows.transpose == [[1, 4], [2, 5], [3, 6]])
    }

    @Test func transpose_twiceReturnsTheOriginal() {
        let rows = [[1, 2], [3, 4], [5, 6]]
        #expect(rows.transpose.transpose == rows)
    }

    @Test func transpose_ofEmptyCollection() {
        let rows: [[Int]] = []
        #expect(rows.transpose.isEmpty)
    }

    @Test func transpose_ofStrings() {
        let rows = ["abc", "def"]
        #expect(rows.transpose == [["a", "d"], ["b", "e"], ["c", "f"]])
    }

    // MARK: text grid transformations

    @Test func flipHorizontal_reversesEachRow() {
        #expect(["ab", "cd"].flipHorizontal() == ["ba", "dc"])
    }

    @Test func flipVertical_reversesRowOrder() {
        #expect(["ab", "cd", "ef"].flipVertical() == ["ef", "cd", "ab"])
    }

    @Test func flipHorizontalAndVertical_rotatesHalfATurn() {
        #expect(["ab", "cd"].flipHorizontalAndVertical() == ["dc", "ba"])
    }

    @Test func flips_workOnNonSquareGrids() {
        #expect(["abc", "def"].flipHorizontal() == ["cba", "fed"])
        #expect(["abc", "def"].flipVertical() == ["def", "abc"])
    }

    @Test func rotateLeft_turnsCounterClockwise() {
        #expect(["ab", "cd"].rotateLeft() == ["bd", "ac"])
        #expect(["abc", "def", "ghi"].rotateLeft() == ["cfi", "beh", "adg"])
    }

    @Test func rotateLeft_fourTimesReturnsTheOriginal() {
        let grid = ["abc", "def", "ghi"]
        #expect(grid.rotateLeft().rotateLeft().rotateLeft().rotateLeft() == grid)
    }

    @Test func rotateLeft_twiceMatchesFlippingBothWays() {
        let grid = ["abc", "def", "ghi"]
        #expect(grid.rotateLeft().rotateLeft() == grid.flipHorizontalAndVertical())
    }
}
