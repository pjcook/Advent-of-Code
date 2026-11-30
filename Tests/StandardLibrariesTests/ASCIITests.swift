import StandardLibraries
import Testing

struct ASCIITests {
    @Test func stringToAscii_returnsByteValues() {
        #expect("A,B\n".toAscii() == [65, 44, 66, 10])
        #expect("".toAscii() == [])
    }

    @Test func intToAscii_returnsCharacter() {
        #expect(65.toAscii() == "A")
        #expect(10.toAscii() == "\n")
    }

    @Test func intToAscii_isNilForInvalidScalars() {
        #expect((-1).toAscii() == nil)
        #expect(0xD800.toAscii() == nil)
    }

    @Test func roundTrip() {
        let text = "Hello, World!"
        #expect(text.toAscii().compactMap { $0.toAscii() }.joined() == text)
    }
}
