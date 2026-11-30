import StandardLibraries
import Testing

struct IntAdditionsTests {

    // MARK: binary

    @Test func binary_unpadded() {
        #expect(10.binary == "1010")
        #expect(0.binary == "0")
    }

    @Test func binary_padLength_padsWithZeros() {
        #expect(5.binary(padLength: 8) == "00000101")
    }

    @Test func binary_padLength_customCharacter() {
        #expect(5.binary(padLength: 8, with: " ") == "     101")
    }

    @Test func binary_padLength_shorterThanValueIsUnchanged() {
        #expect(255.binary(padLength: 4) == "11111111")
    }

    // MARK: padToString

    @Test func padToString_padsWithZeros() {
        #expect(7.padToString(length: 3) == "007")
    }

    @Test func padToString_shorterThanValueIsUnchanged() {
        #expect(12345.padToString(length: 2) == "12345")
    }

    // MARK: isPrime

    @Test(arguments: [2, 3, 5, 7, 11, 13, 97, 7919])
    func isPrime_primes(value: Int) {
        #expect(value.isPrime)
    }

    @Test(arguments: [-7, 0, 1, 4, 9, 15, 25, 100, 7917])
    func isPrime_nonPrimes(value: Int) {
        #expect(!value.isPrime)
    }

    // MARK: length

    @Test(arguments: [(0, 1), (9, 1), (10, 2), (99_999, 5), (1_000_000, 7), (999_999_999_999_999_999, 18)])
    func length_countsDigits(value: Int, expected: Int) {
        #expect(value.length == expected)
    }

    @Test func length_isMinusOneForNegativeValues() {
        #expect((-5).length == -1)
    }

    @Test func length_isMinusOneBeyondEighteenDigits() {
        #expect(1_000_000_000_000_000_000.length == -1)
        #expect(Int.max.length == -1)
    }

    // MARK: isEven / isOdd

    @Test func isEven_isOdd_positiveValues() {
        #expect(0.isEven)
        #expect(!0.isOdd)
        #expect(4.isEven)
        #expect(3.isOdd)
        #expect(!3.isEven)
    }

    @Test func isEven_isOdd_negativeValues() {
        #expect((-2).isEven)
        #expect(!(-2).isOdd)
        #expect((-3).isOdd)
        #expect(!(-3).isEven)
    }

    // MARK: findGCD / findLCM

    @Test func findGCD_findLCM_matchMathFunctions() {
        #expect(findGCD(12, 18) == greatestCommonDivisor(12, 18))
        #expect(findLCM(n1: 4, n2: 6) == lowestCommonMultiple(4, 6))
    }
}
