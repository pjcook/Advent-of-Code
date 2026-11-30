import XCTest
import InputReader
import Year2026

class Day7Tests: XCTestCase {
    
    let input = Input("Day7.input", Bundle.module).lines
    let day = Day7()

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
