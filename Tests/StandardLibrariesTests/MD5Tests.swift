import StandardLibraries
import Testing

struct MD5Tests {
    @Test(arguments: [
        ("", "d41d8cd98f00b204e9800998ecf8427e"),
        ("abc", "900150983cd24fb0d6963f7d28e17f72"),
        ("The quick brown fox jumps over the lazy dog", "9e107d9d372bb6826bd81d3542a419d6"),
    ])
    func knownHashes(input: String, expected: String) {
        #expect(generateMD5Hash(for: input) == expected)
    }

    @Test func hashIsAlways32Characters() {
        // "abc" contains a 0x01 byte, which must be zero padded to "01".
        #expect(generateMD5Hash(for: "abc").count == 32)
    }
}
