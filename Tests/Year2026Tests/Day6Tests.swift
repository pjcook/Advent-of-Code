import XCTest
import InputReader
import StandardLibraries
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
        let p1 = Point(47,30)
        let p2 = Point(29,59)
        let p3 = Point(56,35)
        XCTAssertEqual(Point(35,57), day.part2(input, pointWithID: 2026, p1: p1, p2: p2, p3: p3))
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

    func test_part2_example() {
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
        let p1 = Point(11,20)
        let p2 = Point(10,22)
        let p3 = Point(12,20)
        XCTAssertEqual(Point(12,22), day.part2(input, pointWithID: 7, p1: p1, p2: p2, p3: p3))
    }
}
