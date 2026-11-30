import StandardLibraries

/// Day 2: Password Philosophy.
///
/// Each line holds a password policy and a password, e.g. `1-3 a: abcde`. Part 1 reads the two
/// numbers as the minimum and maximum number of times the letter may appear. Part 2 reads them as
/// two 1-based positions, exactly one of which must contain the letter.
public struct Day2 {
    public init() {}

    /// One parsed line of the password database.
    public struct PasswordItem {
        let min: Int
        let max: Int
        let test: Character
        let password: String

        private static let regex = try! RegularExpression(pattern: #"^(\d+)-(\d+) (\w): (\w+)$"#)

        /// Parses a line such as `1-3 a: abcde`; returns `nil` for blank or malformed lines.
        public init?(_ input: String) {
            guard let match = try? Self.regex.match(input),
                  let min = try? match.integer(at: 0),
                  let max = try? match.integer(at: 1),
                  let test = try? match.string(at: 2).first,
                  let password = try? match.string(at: 3)
            else { return nil }
            self.min = min
            self.max = max
            self.test = test
            self.password = password
        }
    }

    /// Part 1 rule: the letter occurs between `min` and `max` times (inclusive).
    public func validate(_ item: PasswordItem) -> Bool {
        (item.min...item.max).contains(item.password.count(where: { $0 == item.test }))
    }

    /// Part 2 rule: the letter is at exactly one of the 1-based positions `min` and `max`.
    ///
    /// Comparing the two booleans with `!=` is an exclusive-or, so a letter at both positions
    /// (or neither) is rejected.
    public func validate2(_ item: PasswordItem) -> Bool {
        hasCharacter(item.test, at: item.min - 1, in: item.password)
            != hasCharacter(item.test, at: item.max - 1, in: item.password)
    }

    /// Whether `character` sits at the 0-based `offset`; positions past the end never match.
    private func hasCharacter(_ character: Character, at offset: Int, in password: String) -> Bool {
        guard offset >= 0, offset < password.count else { return false }
        let index = password.index(password.startIndex, offsetBy: offset)
        return password[index] == character
    }
}
