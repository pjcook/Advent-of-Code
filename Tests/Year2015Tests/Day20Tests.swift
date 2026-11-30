import XCTest
import InputReader
import Year2015

class Day20Tests: XCTestCase {
    
    let day = Day20()

    func test_part1() {
        XCTAssertEqual(831600, day.part1(36000000))
    }
    
    func test_part1_example() {
        // Houses 1...9 receive 10, 30, 40, 70, 60, 120, 80, 150 and 130 presents.
        XCTAssertEqual(1, day.part1(10))
        XCTAssertEqual(2, day.part1(30))
        XCTAssertEqual(3, day.part1(40))
        XCTAssertEqual(4, day.part1(60))
        XCTAssertEqual(6, day.part1(80))
        XCTAssertEqual(6, day.part1(120))
        XCTAssertEqual(8, day.part1(130))
        XCTAssertEqual(8, day.part1(150))
    }
    
    func test_part2() {
        XCTAssertEqual(884520, day.part2(36000000))
    }
    
//    func test_example() {
//        XCTAssertEqual(1, day.part1(10))
//        XCTAssertEqual(2, day.part1(30))
//        XCTAssertEqual(3, day.part1(40))
//        XCTAssertEqual(4, day.part1(70))
//        XCTAssertEqual(4, day.part1(60))
//        XCTAssertEqual(6, day.part1(120))
//        XCTAssertEqual(6, day.part1(80))
//        XCTAssertEqual(8, day.part1(150))
//        XCTAssertEqual(8, day.part1(130))
//    }
}
