import XCTest
import InputReader
import Year2026

class Day6Tests: XCTestCase {
    
    let input = Input("Day6.input", Bundle.module).lines
    let day = Day6()

    func test_part1() {
        //        measure {
        XCTAssertEqual(1142, day.part1(input))
        //        }
    }

    func test_part2() {
        //        measure {
        XCTAssertEqual(0, day.part2(input))
        //        }
    }
}

extension Day6Tests {
    func test_part1_example() {
        /*
         4--9--2
         |  |  |
         1--6--5
         |  |  |
         3--8--7
         */
        let input = """
            7-8
            6-9,8
            1-4,6
            5-7,6,2
            9-2,4
            3-1
            8-3
            """.lines
        XCTAssertEqual(6, day.part1(input))
    }
}
