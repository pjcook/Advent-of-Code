import XCTest
import InputReader
import Year2026

class Day2Tests: XCTestCase {
    
    let input = Input("Day2.input", Bundle.module).input
    let day = Day2()

    func test_part1() {
        //        measure {
        XCTAssertEqual(3400, day.part1(input))
        //        }
    }

    func test_part1_example1() {
        //        measure {
        XCTAssertEqual(16, day.part1("obbvb"))
        //        }
    }

    func test_part1_example2() {
        //        measure {
        XCTAssertEqual(11, day.part1("roygbv"))
        //        }
    }

    func test_part1_example3() {
        //        measure {
        XCTAssertEqual(30, day.part1("vbgyor"))
        //        }
    }

    func test_part1_example4() {
        //        measure {
        XCTAssertEqual(35, day.part1("vvvvvv"))
        //        }
    }

    func test_part2() {
        //        measure {
        XCTAssertEqual(5599, day.part2(input))
        //        }
    }

    func test_part2_example1() {
        //        measure {
        XCTAssertEqual(32, day.part2("rybryb"))
        //        }
    }

    func test_part2_example2() {
        //        measure {
        XCTAssertEqual(33, day.part2("vrvbvg"))
        //        }
    }
}
