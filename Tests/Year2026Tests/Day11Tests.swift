import XCTest
import InputReader
import Year2026
import StandardLibraries

class Day11Tests: XCTestCase {
    
    let input = Input("Day11.input", Bundle.module).lines
    let day = Day11()

    func test_part1() {
        //        measure {
        XCTAssertEqual(13651832, day.part1(input))
        //        }
    }

    func test_part2() {
        //        measure {
        XCTAssertEqual(20780547, day.part2(input))
        //        }
    }
}

extension Day11Tests {
    func test_part1_example() {
        let input = """
            acc = acc + 48 if acc < 460
            acc = 1538 - acc
            acc = 2109 - acc if acc > 1055
            acc = acc + 513
            acc = acc + -8 if acc > 1554
            acc = 3937 - acc
            acc = 4773 - acc if acc > 2385
            acc = acc + 1 if acc > 2380
            acc = 4765 - acc if acc < 2382
            acc = acc + -1 if acc < 2384
            acc = 4769 - acc if acc < 2385
            acc = acc + -359
            """.lines
        XCTAssertEqual(3545, day.part1(input))
    }

    func test_part2_example() {
        let input = """
            acc = acc + 48 if acc < 460
            acc = 1538 - acc
            acc = 2109 - acc if acc > 1055
            acc = acc + 513
            acc = acc + -8 if acc > 1554
            acc = 3937 - acc
            acc = 4773 - acc if acc > 2385
            acc = acc + 1 if acc > 2380
            acc = 4765 - acc if acc < 2382
            acc = acc + -1 if acc < 2384
            acc = 4769 - acc if acc < 2385
            acc = acc + -359
            """.lines
        XCTAssertEqual(40, day.part2(input))
    }
    /*
     412, 415, 416, 421, 422, 423, 424, 429, 430, 433, 438, 441, 442, 447,
     448, 449, 450, 455, 456, 459, 460, 463, 464, 469, 470, 471, 472, 477,
     478, 481, 486, 489, 490, 495, 496, 497, 498, 503, 504, 507
     */

    func test_part2_example2() {
        let input = """
            acc = acc + 48 if acc < 460
            acc = 1538 - acc
            acc = 2109 - acc if acc > 1055
            acc = acc + 513
            acc = acc + -8 if acc > 1554
            acc = 3937 - acc
            acc = 4773 - acc if acc > 2385
            acc = acc + 1 if acc > 2380
            acc = 4765 - acc if acc < 2382
            acc = acc + -1 if acc < 2384
            acc = 4769 - acc if acc < 2385
            acc = acc + -359
            """.lines
        XCTAssertEqual(2026, day.calculate(415, with: input))
    }
}
