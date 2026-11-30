import StandardLibraries

/// Day 4: Security Through Obscurity.
///
/// Each room is `encrypted-name-sectorID[checksum]`. A room is real when the checksum is the five
/// most common letters of the name (ties broken alphabetically). Real rooms' names are encrypted
/// with a Caesar cipher whose shift is the sector ID.
public struct Day4 {
    public init() {}

    /// Part 1: the sum of the sector IDs of the real rooms.
    public func part1(_ input: [String]) -> Int {
        input.reduce(0) { total, line in
            let (components, sectorID, checksum) = parse(line)
            return total + (expectedChecksum(for: components) == checksum ? sectorID : 0)
        }
    }

    /// Part 2: the sector ID of the room where North Pole objects are stored.
    public func part2(_ input: [String]) -> Int {
        for line in input where decrypt(line) == "northpole object storage" {
            return parse(line).1
        }

        return -1
    }

    /// Decrypts the room name by shifting each letter forward by the sector ID (mod 26).
    /// Dashes become spaces.
    public func decrypt(_ input: String) -> String {
        let (components, sectorID, _) = parse(input)
        let shift = sectorID % 26
        let letters = Alphabet.lettersList

        return components
            .map { component in
                String(component.compactMap { letter in
                    letters.firstIndex(of: letter).map { letters[($0 + shift) % 26] }
                })
            }
            .joined(separator: " ")
    }

    /// Splits `aaaaa-bbb-z-y-x-123[abxyz]` into the name parts, the sector ID and the checksum.
    public func parse(_ input: String) -> ([String], Int, String) {
        let parts = input.replacing("]", with: "").split(separator: "[")
        let checksum = String(parts[1])
        var components = parts[0].split(separator: "-")
        let sectorID = Int(components.removeLast()) ?? 0
        return (components.map(String.init), sectorID, checksum)
    }

    /// The five most common letters, most common first and alphabetical among equals.
    private func expectedChecksum(for components: [String]) -> String {
        var counts = [Character: Int]()
        for letter in components.joined() {
            counts[letter, default: 0] += 1
        }

        let top = counts.sorted { lhs, rhs in
            lhs.value == rhs.value ? lhs.key < rhs.key : lhs.value > rhs.value
        }
        return String(top.prefix(5).map(\.key))
    }
}
