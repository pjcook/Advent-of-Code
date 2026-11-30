/// Day 16: Dragon Checksum.
///
/// A short seed is stretched into random-looking data with the "dragon curve" rule - append a `0`
/// and then the reverse of the data with every bit flipped - until it fills the disk. The checksum
/// is then built by repeatedly comparing pairs of bits (equal gives `1`, different gives `0`)
/// until the checksum has an odd length.
public struct Day16 {
    public init() {}

    /// The checksum of the data once it has been stretched to fill a disk of `length` bits.
    /// Part 2 is the same puzzle with a much larger disk.
    public func part1(_ input: String, length: Int) -> String {
        let values = makeCorrectLength(input, length: length)
        return String(calculateChecksum(Array(values.prefix(length))).map { $0 ? "1" : "0" })
    }
}

extension Day16 {
    /// Applies the dragon curve step until there are at least `length` bits.
    func makeCorrectLength(_ input: String, length: Int) -> [Bool] {
        var values = input.map { $0 == "1" }

        while values.count < length {
            let flipped = values.reversed().map(!)
            values.append(false)
            values.append(contentsOf: flipped)
        }

        return values
    }

    /// Reduces the data pair by pair until the result has odd length. The data is always an even
    /// multiple of the final length, so each pass halves it cleanly.
    func calculateChecksum(_ values: [Bool]) -> [Bool] {
        var checksum = values

        while checksum.count.isMultiple(of: 2) {
            checksum = stride(from: 0, to: checksum.count, by: 2).map { checksum[$0] == checksum[$0 + 1] }
        }

        return checksum
    }
}
