import XCTest
import InputReader
import StandardLibraries
import Year2026

class Day8Tests: XCTestCase {
    
    let input = Input("Day8.input", Bundle.module).lines
    let day = Day8()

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
