import XCTest
import InputReader
import StandardLibraries
import Year2026

class Day7Tests: XCTestCase {
    
    let input = Input("Day7.input", Bundle.module).lines
    let day = Day7()

    func test_part1() {
        //        measure {
        XCTAssertEqual(Point(18890,14567), day.part1(input))
        //        }
    }

    func test_part2() {
        //        measure {
        XCTAssertEqual(Point(10034,12343), day.part2(input))
        //        }
    }
}

extension Day7Tests {
    func test_part1_example() {
        let input = """
            A is at 10606,13707
            B is +17,-161 from A
            C is -91,+60 from D
            E is at 10379,13888
            G is +0,-0 from H
            SHOVEL is between F and C
            F is at 9960,13817
            D is between E and B
            """.lines
        XCTAssertEqual(Point(10185,13797), day.part1(input))
    }

    func test_part1_example2() {
        let input = """
            A is at 10606,13707
            B is +17,-161 from A
            C is -91,+60 from D
            E is at 10379,13888
            G is +0,-0 from H
            SHOVEL is between F and C
            F is at 9960,13817
            D is between E and B
            """.lines
        XCTAssertEqual(Point(10185,13797), day.part1b(input))
    }

    func test_part2_example() {
        let input = """
            A is at 10606,13707
            B is +17,-161 from A
            C is -91,+60 from D
            E is at 10379,13888
            G is +0,-0 from H
            SHOVEL is between F and C
            F is at 9960,13817
            D is between E and B
            SHOVEL is +10,+10 from X
            """.lines
        XCTAssertEqual(Point(10175,13787), day.part2(input))
    }
}
