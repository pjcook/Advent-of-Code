import XCTest
import InputReader
import Year2026

class Day3Tests: XCTestCase {
    
    let input = Input("Day3.input", Bundle.module).lines
    let day = Day3()

    func test_part1() {
        //        measure {
        XCTAssertEqual(318, day.part1(input))
        //        }
    }

    func test_part2() {
        //        measure {
        XCTAssertEqual(1284, day.part2(input))
        //        }
    }
}

// Part 1 Examples
extension Day3Tests {
    // each of these small maps contains one square
    func test_part1_example1() {
        let input = """
            #...#
            .....
            .....
            .....
            #...#
            """.lines
        XCTAssertEqual(1, day.part1(input))
    }

    func test_part1_example2() {
        let input = """
            .#..#
            .....
            .....
            .#..#
            .....
            """.lines
        XCTAssertEqual(1, day.part1(input))
    }

    func test_part1_example3() {
        let input = """
            .....
            .....
            .##..
            .##..
            .....
            """.lines
        XCTAssertEqual(1, day.part1(input))
    }

    func test_part1_example4() {
        let input = """
            #.###
            .##.#
            ##.##
            .#.#.
            .##.#
            """.lines
        XCTAssertEqual(1, day.part1(input))
    }

    // each of these contains 2 squares
    func test_part1_example5() {
        let input = """
            #..#
            .##.
            .##.
            #..#
            """.lines
        XCTAssertEqual(2, day.part1(input))
    }

    func test_part1_example6() {
        let input = """
            #...#
            .....
            ..#.#
            .....
            #.#.#
            """.lines
        XCTAssertEqual(2, day.part1(input))
    }

    func test_part1_example7() {
        let input = """
            #...#..
            .......
            ..#...#
            .......
            #...#..
            .......
            ..#...#
            """.lines
        XCTAssertEqual(2, day.part1(input))
    }

    func test_part1_example8() {
        let input = """
            .##..
            .##.#
            .....
            #.##.
            ..##.
            """.lines
        XCTAssertEqual(2, day.part1(input))
    }

    // 5 squares
    func test_part1_example9() {
        let input = """
            #.#.#
            .....
            #.#.#
            .....
            #.#.#
            """.lines
        XCTAssertEqual(5, day.part1(input))
    }

    // 30 squares
    func test_part1_example10() {
        let input = """
            #####
            #####
            #####
            #####
            #####
            """.lines
        XCTAssertEqual(30, day.part1(input))
    }
}

// Part 2 Examples
extension Day3Tests {
    // each of these small maps contains one square
    func test_part2_example1() {
        let input = """
            #...#
            .....
            .....
            .....
            #...#
            """.lines
        XCTAssertEqual(1, day.part2(input))
    }

    func test_part2_example2() {
        let input = """
            .#...
            ....#
            .....
            #....
            ...#.
            """.lines
        XCTAssertEqual(1, day.part2(input))
    }

    func test_part2_example3() {
        let input = """
            ..#..
            .....
            #...#
            .....
            ..#..
            """.lines
        XCTAssertEqual(1, day.part2(input))
    }

    func test_part2_example4() {
        let input = """
            ....#..
            .......
            #......
            .......
            ......#
            .......
            ..#....
            """.lines
        XCTAssertEqual(1, day.part2(input))
    }

    // 6 squares
    func test_part2_example5() {
        let input = """
            #..#..#
            .......
            .......
            #..#..#
            .......
            .......
            #..#..#
            """.lines
        XCTAssertEqual(6, day.part2(input))
    }

    func test_part2_example6() {
        let input = """
            ..#....
            ....#..
            .#....#
            ...#...
            #....#.
            ..#....
            ....#..
            """.lines
        XCTAssertEqual(6, day.part2(input))
    }

    // 5 squares
    func test_part2_example7() {
        let input = """
            #.###
            .##.#
            ##.##
            .#.#.
            .##.#
            """.lines
        XCTAssertEqual(5, day.part2(input))
    }

    // 196 squares
    func test_part2_example8() {
        let input = """
            #######
            #######
            #######
            #######
            #######
            #######
            #######
            """.lines
        XCTAssertEqual(196, day.part2(input))
    }
}
