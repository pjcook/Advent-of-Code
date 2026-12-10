import XCTest
import InputReader
import Year2026

class Day9Tests: XCTestCase {
    
    let input = Input("Day9.input", Bundle.module).lines
    let day = Day9()

    func test_part1() {
        //        measure {
        XCTAssertEqual(8027335701, day.part1(input))
        //        }
    }

    func test_part2() {
        //        measure {
        XCTAssertEqual(8736555205, day.part2(input))
        //        }
    }
}

extension Day9Tests {
    func test_part1_example() {
        let input = """
            ...#..
            ......
            F...F.
            L..7..
            ......
            ...#..
            """.lines
        XCTAssertEqual(290521, day.part1(input))
    }

    func test_part1_example2() {
        let input = """
            F-7
            |#|
            L-J
            """.lines
        XCTAssertEqual(50104, day.calculateCost(input))
    }

    func test_part1_example3() {
        let input = """
            ..........
            .|.F..|...
            ..|....-..
            ...L.F-..J
            L...#...-.
            .....-...|
            ..7#L..|..
            |.........
            ..||..-.-.
            ..........
            """.lines
        XCTAssertEqual(1853455, day.part1(input))
    }

    func test_part2_example1() {
        let input = """
            F-7#F7
            L.....
            F..JF.
            L..7..
            F.....
            L-J#LJ
            """.lines
        XCTAssertEqual(662985, day.part2(input))
        /*
         F-7#F7
         L7|FJ|
         FJLJFJ
         L7F7L7
         FJ|L7|
         L-J#LJ
         */
    }

    func test_part2_example2() {
        let input = """
            ..........
            .|.F..|...
            ..|....-..
            ...L.F-..J
            L...#...-.
            .....-...|
            ..7#L..|..
            |.........
            ..||..-.-.
            ..........
            """.lines
        XCTAssertEqual(2663193, day.part2(input))
    }
}
