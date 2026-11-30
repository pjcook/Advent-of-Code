import XCTest
import InputReader
import Year2026

class Day10Tests: XCTestCase {
    
    let input = Input("Day10.input", Bundle.module).lines
    let day = Day10()

    func test_part1() {
        //        measure {
        XCTAssertEqual(0, day.part1(input))
        //        }
    }

    func test_part2() {
        //        measure {
        XCTAssertEqual(0, day.part2(input))
        //        }
    }
}
