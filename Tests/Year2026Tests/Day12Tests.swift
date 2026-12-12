import XCTest
import InputReader
import StandardLibraries
import Year2026

class Day12Tests: XCTestCase {

    let input = Input("Day12.input", Bundle.module).lines
    let day = Day12()

    func test_part1() {
        //        measure {
        XCTAssertEqual(934258837295946, day.part1(input))
        //        }
    }
}

extension Day12Tests {
    /// The example from the puzzle description.
    static let example = """
        Room "T":

        92tt9
        2929t
        TTt2T
        ttt29
        99t9t

        ##.##
        ##..#
        ..#..
        #...#
        ##.##


        Room "t":

        t9tt9
        9t2tt
        t9t9t
        tt22t
        9tt29

        ##.##
        ##..#
        ..#..
        #..##
        ##.##


        Room "9":

        92229
        ttt9t
        t2ttt
        t9t29
        9tt9t

        ##.##
        ###.#
        ..#..
        #.###
        ##.##


        Room "2":

        92299
        222t2
        222t2
        9t222
        29229

        ##.##
        #..##
        ..#..
        ##..#
        ##.##
        """.lines

    /// The example's route across the map after 8 expansions.
    func test_part1_example() {
        XCTAssertEqual(19472200, day.part1(Self.example))
    }
}
