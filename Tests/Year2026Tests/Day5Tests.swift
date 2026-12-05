import XCTest
import InputReader
import StandardLibraries
import Year2026

class Day5Tests: XCTestCase {
    
    let input = Input("Day5.input", Bundle.module).input
    let day = Day5()

    func test_part1() {
        //        measure {
        XCTAssertEqual(19096, day.part1(input))
        //        }
    }

    func test_part2() {
        //        measure {
        XCTAssertEqual(40829482, day.part2(input))
        //        }
    }
}

extension Day5Tests {
    func test_part1_example() {
        XCTAssertEqual(4268, day.part1("[9] [*9] [/2] [1->9] [oct] [bksp]"))
    }

    func test_part2_example() {
        XCTAssertEqual(35332647, day.part2("[9] [*9] [/2] [1->9] [oct] [bksp]"))
    }
}
