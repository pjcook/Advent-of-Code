import Foundation
import InputReader
import Testing

struct InputTests {

    @Test func lines_splitsOnNewlines() {
        #expect(Input("a\nb\nc").lines == ["a", "b", "c"])
    }

    @Test func lines_keepsEmptyLines() {
        #expect("a\n\nb".lines == ["a", "", "b"])
    }

    @Test func lines_trailingNewlineProducesEmptyLastLine() {
        #expect("a\nb\n".lines == ["a", "b", ""])
    }

    @Test func integers_skipsLinesThatAreNotIntegers() {
        let input = Input("1\n-2\n\nabc\n40")
        #expect(input.integers == [1, -2, 40])
    }

    @Test func stringIntegers_matchesInputIntegers() {
        #expect("5\n6\nx\n7".integers == [5, 6, 7])
    }

    @Test func delimited_convertsEachPiece() {
        let values = Input("1,2,4").delimited(",") { Int($0)! }
        #expect(values == [1, 2, 4])
    }

    @Test func delimited_withOptionalCast_keepsFailuresAsNil() {
        let values = Input("1,x,4").delimited(",", cast: Int.init)
        #expect(values == [1, nil, 4])
    }

    @Test func delimited_dropsEmptyPieces() {
        let values = Input("a,,b,").delimited(",") { $0 }
        #expect(values == ["a", "b"])
    }

    @Test func init_withBundleResource_trimsByDefault() {
        let input = Input("Day2.input", Bundle.module)
        #expect(input.input == input.input.trimmingCharacters(in: .whitespacesAndNewlines))
    }

    @Test func init_withBundleResource_canKeepWhitespace() {
        let trimmed = Input("Day2.input", Bundle.module)
        let untrimmed = Input("Day2.input", Bundle.module, trimming: false)
        #expect(untrimmed.input.count >= trimmed.input.count)
        #expect(untrimmed.input.hasPrefix(trimmed.input))
    }

    @Test func readInputAsStrings_throwsForMissingResource() {
        #expect(throws: InputErrors.self) {
            try readInputAsStrings(filename: "DoesNotExist.input", bundle: Bundle.module)
        }
    }

    @Test func readInputAsIntegers_throwsForMissingResource() {
        #expect(throws: InputErrors.self) {
            try readInputAsIntegers(filename: "DoesNotExist.input", bundle: Bundle.module)
        }
    }
}
