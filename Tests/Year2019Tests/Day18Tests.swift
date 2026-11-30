//
//  Day18Tests.swift
//  Year2019Tests
//
//  Created by PJ COOK on 17/12/2019.
//  Copyright © 2019 Software101. All rights reserved.
//

import XCTest
import InputReader
import Year2019

class Day18Tests: XCTestCase {
    let input = Input("Day18.input", Bundle.module).lines
    let day = Day18()

    func test_part1() {
        XCTAssertEqual(4248, day.part1(input))
    }
    
    func test_part1b_example() {
        let input = """
#########
#b.A.@.a#
#########
""".lines
        XCTAssertEqual(8, day.part1(input))
    }
    
    func test_part1b_example2() {
        let input = """
########################
#...............b.C.D.f#
#.######################
#.....@.a.B.c.d.A.e.F.g#
########################
""".lines
        XCTAssertEqual(132, day.part1(input))
    }
    
    func test_part1b_example3() {
        let input = """
#################
#i.G..c...e..H.p#
########.########
#j.A..b...f..D.o#
########@########
#k.E..a...g..B.n#
########.########
#l.F..d...h..C.m#
#################
""".lines
        // a, f, b, j, g, n, h, d, l, o, e, p, c, i, k, m
        XCTAssertEqual(136, day.part1(input))
    }
    
    func test_part1b_example4() {
        let input = """
########################
#@..............ac.GI.b#
###d#e#f################
###A#B#C################
###g#h#i################
########################
""".lines
        XCTAssertEqual(81, day.part1(input))
    }
    
    func test_part2b() {
//        measure {
        XCTAssertEqual(1878, day.part2(input))
//        }
    }
}
