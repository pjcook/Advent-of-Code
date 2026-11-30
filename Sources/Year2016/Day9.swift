/// Day 9: Explosives in Cyberspace.
///
/// The input is compressed with markers like `(3x2)`, meaning "repeat the next 3 characters 2
/// times". Building the expanded text is unnecessary - only its length is needed. A marker
/// contributes `length * repeat` characters (part 1), or, when markers inside the repeated section
/// also expand (part 2), `decompressedLength(section) * repeat`.
public struct Day9 {
    public init() {}

    /// Part 1: the decompressed length when markers inside repeated sections are left alone.
    public func part1(_ input: String) -> Int {
        decompressedLength(of: Array(input), recursive: false)
    }

    /// Part 2: the decompressed length when repeated sections are themselves decompressed.
    public func part2(_ input: String) -> Int {
        findDecompressedLength(of: input)
    }

    func findDecompressedLength(of input: String) -> Int {
        decompressedLength(of: Array(input), recursive: true)
    }

    /// Walks the text once. Plain characters count as one (whitespace is ignored); a marker
    /// skips over the section it covers and adds the section's length times the repeat count.
    private func decompressedLength(of text: [Character], recursive: Bool) -> Int {
        var length = 0
        var index = 0

        while index < text.count {
            guard text[index] == "(",
                  let close = text[index...].firstIndex(of: ")"),
                  let marker = parseMarker(text[(index + 1)..<close]) else {
                if !text[index].isWhitespace { length += 1 }
                index += 1
                continue
            }

            let sectionStart = close + 1
            let sectionEnd = min(sectionStart + marker.length, text.count)
            let section = Array(text[sectionStart..<sectionEnd])
            let sectionLength = recursive ? decompressedLength(of: section, recursive: true) : section.count
            length += sectionLength * marker.repeats
            index = sectionEnd
        }

        return length
    }

    /// Reads the inside of a marker, such as `3x2`, into a section length and a repeat count.
    private func parseMarker(_ text: ArraySlice<Character>) -> (length: Int, repeats: Int)? {
        let parts = text.split(separator: "x")
        guard parts.count == 2, let length = Int(String(parts[0])), let repeats = Int(String(parts[1])) else { return nil }
        return (length, repeats)
    }
}
