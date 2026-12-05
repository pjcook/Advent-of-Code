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

    func test_part1_example1_cost() {
        XCTAssertEqual(3, day.cost(of: "rgbrgbrgbr"))
        XCTAssertEqual(2, day.cost(of: "?rv"))
        XCTAssertEqual(5, day.cost(of: "o??v???y"))
        XCTAssertEqual(4, day.cost(of: "??bg?v??"))
        XCTAssertEqual(1, day.cost(of: "??b?????"))
        XCTAssertEqual(1, day.cost(of: "???"))
    }

    func test_cost_singleColour() {
        XCTAssertEqual(1, day.cost(of: "rrrr"))
    }

    func test_part2_example1() {
        let input = """
            rro??
            ?g
            ?g???
            ??r?????
            ??g?
            ??
            yy?v?o
            ???v
            b?g??
            ?y??v?or
            ????r?o
            ??
            ?????
            ?r??v?r
            """.lines
        XCTAssertEqual(16, day.part2(input))
    }

    func test_part2_example1_longBarcode() {
        XCTAssertEqual(16, day.cost(of: "rro???g?g?????r???????g???yy?v?o???vb?g???y??v?or????r?o????????r??v?r"))
    }
}
