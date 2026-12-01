import XCTest
import InputReader
import Year2026

class Day1Tests: XCTestCase {
    
    let input = Input("Day1.input", Bundle.module).integers
    let day = Day1()

    func test_part1() {
//        measure {
        XCTAssertEqual(183804900, day.part1(input))
//        }
    }

    func test_part1_example() {
        let input = """
            57
            57
            55
            57
            76
            78
            57
            45
            43
            78
            43
            76
            43
            78
            57
            45
            57
            76
            43
            43
            76
            """.integers
        XCTAssertEqual(186276, day.part1(input))
    }

    func test_part2() {
//        measure {
        XCTAssertEqual(205555632, day.part2(input))
//        }
    }
}

