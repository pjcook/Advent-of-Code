import XCTest
import InputReader
import Year2026

class Day4Tests: XCTestCase {
    
    let input = Input("Day4.input", Bundle.module).lines
    let day = Day4()

    func test_part1() {
        //        measure {
        // 4030
        XCTAssertEqual(8039, day.part1(input))
        //        }
    }

    func test_part2() {
        //        measure {
        XCTAssertEqual(1765, day.part2(input))
        //        }
    }
}

extension Day4Tests {
    func test_part1_example1() {
        let input = """
            rgbrgbrgbr
            ?rv
            o??v???y
            ??bg?v??
            ??b?????
            ???
            """.lines
        XCTAssertEqual(16, day.part1(input))
    }

    func test_part1_example1_findRepeatingPattern() {
        XCTAssertEqual("rgb", day.findRepeatingPattern(for: "rgbrgbrgbr"))
        XCTAssertEqual("vr", day.findRepeatingPattern(for: "?rv"))
        XCTAssertEqual("o?yv?", day.findRepeatingPattern(for: "o??v???y"))
        XCTAssertEqual("?vbg", day.findRepeatingPattern(for: "??bg?v??"))
    }

    func test_part2_example1() {
        XCTAssertEqual("rrovbrgog?yy?vro", day.findRepeatingPattern(for: "rro???g?g?????r???????g???yy?v?o???vb?g???y??v?or????r?o????????r??v?r"))
    }
}
