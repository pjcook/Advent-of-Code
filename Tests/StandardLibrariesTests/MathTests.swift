import Foundation
import StandardLibraries
import Testing

struct MathTests {

    // MARK: angles

    @Test func radiansToDegrees_convertsKnownAngles() {
        #expect(abs(radiansToDegrees(.pi) - 180) < 1e-9)
        #expect(abs(radiansToDegrees(.pi / 2) - 90) < 1e-9)
        #expect(radiansToDegrees(0) == 0)
    }

    @Test func degreesToRadians_convertsKnownAngles() {
        #expect(abs(degreesToRadians(180) - .pi) < 1e-9)
        #expect(abs(degreesToRadians(90) - .pi / 2) < 1e-9)
        #expect(degreesToRadians(0) == 0)
    }

    // MARK: mod

    @Test func doubleMod_positiveValues() {
        #expect((7.0).mod(3) == 1)
        #expect((6.0).mod(3) == 0)
    }

    @Test func doubleMod_negativeValueWrapsToPositive() {
        #expect((-1.0).mod(3) == 2)
        #expect((-7.0).mod(3) == 2)
    }

    @Test func decimalMod_positiveValues() {
        #expect(Decimal(10).mod(3) == 1)
        #expect(Decimal(9).mod(3) == 0)
    }

    @Test func decimalRound_truncatesFractionalDigits() throws {
        let value = try #require(Decimal(string: "3.789"))
        #expect(value.round(to: 2) == Decimal(string: "3.78"))
        #expect(value.round(to: 0) == 3)
    }

    // MARK: pow

    @Test(arguments: [(2, 10, 1024), (7, 0, 1), (5, 1, 5), (3, 3, 27), (-2, 3, -8), (0, 5, 0)])
    func pow_integerPowers(base: Int, power: Int, expected: Int) {
        #expect(pow(base, power) == expected)
    }

    @Test func pow_staysExactForLargeResults() {
        #expect(pow(2, 62) == 4_611_686_018_427_387_904)
    }

    // MARK: greatestCommonDivisor

    @Test(arguments: [(12, 18, 6), (7, 13, 1), (0, 5, 5), (5, 0, 5), (0, 0, 0), (-4, 6, 2), (-4, -6, 2), (100, 100, 100)])
    func greatestCommonDivisor_cases(x: Int, y: Int, expected: Int) {
        #expect(greatestCommonDivisor(x, y) == expected)
    }

    // MARK: lowestCommonMultiple

    @Test(arguments: [(4, 6, 12), (3, 5, 15), (7, 7, 7), (0, 5, 0), (5, 0, 0), (21, 6, 42)])
    func lowestCommonMultiple_twoValues(x: Int, y: Int, expected: Int) {
        #expect(lowestCommonMultiple(x, y) == expected)
    }

    @Test func lowestCommonMultiple_array() {
        #expect(lowestCommonMultiple([3, 5, 7]) == 105)
        #expect(lowestCommonMultiple([2, 4, 6]) == 12)
        #expect(lowestCommonMultiple([4]) == 4)
    }

    @Test func lowestCommonMultiple_emptyArrayIsOne() {
        #expect(lowestCommonMultiple([]) == 1)
    }
}
