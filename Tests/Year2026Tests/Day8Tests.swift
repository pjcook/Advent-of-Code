import XCTest
import InputReader
import StandardLibraries
import Year2026

class Day8Tests: XCTestCase {
    
//    let input = Input("Day8.input", Bundle.module).lines
    let day = Day8()

    func test_part1() {
        //        measure {
        XCTAssertEqual("wmdjrpqjtwmqrptw", day.part1(seed: "rdjqmwtp", start: 1672, length: 16))
        //        }
    }

    func test_part2() {
        //        measure {
        XCTAssertEqual("djrpttjqmdjrpmwm", day.part2(seed: "rdjqmwtp", start: 1672, length: 16))
        //        }
    }
}

extension Day8Tests {
    func test_part1_example() {
        XCTAssertEqual("dceacbed", day.part1(seed: "abcde", start: 60, length: 8))
    }

    func test_part2_example() {
        XCTAssertEqual("edebcaac", day.part2(seed: "abcde", start: 60, length: 8))
    }
}
