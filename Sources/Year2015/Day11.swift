import StandardLibraries

/// Day 11: Corporate Policy.
///
/// Santa's password is eight lowercase letters. To pick the next one, increment the password
/// like an odometer (`xz` → `ya`) until it satisfies the password policy. Part 2 asks for the
/// next valid password after the one found in part 1.
///
/// Passwords are passed around as arrays of one-letter strings.
public struct Day11 {
    public init() {}

    public let validCharacters = ["a", "b", "c", "d", "e", "f", "g", "h", "i", "j", "k", "l", "m", "n", "o", "p", "q", "r", "s", "t", "u", "v", "w", "x", "y", "z"]

    /// The letters a password may contain. `i`, `o` and `l` are forbidden because they are
    /// easily mistaken for other characters, so incrementing skips straight past them.
    public let validIncrementCharacters = ["a", "b", "c", "d", "e", "f", "g", "h", "j", "k", "m", "n", "p", "q", "r", "s", "t", "u", "v", "w", "x", "y", "z"]

    /// Part 1: the next valid password after `input`.
    ///
    /// Increments first, so an input that is already valid is not returned as its own successor.
    public func part1(_ input: [String]) -> String {
        var password = increment(input)
        while !isValid(password) {
            password = increment(password)
        }
        return password.joined()
    }

    /// Part 2: the next valid password after `input`. It is the same search as part 1, run on the
    /// part 1 answer.
    public func part2(_ input: [String]) -> String {
        part1(input)
    }

    /// Whether a password has an increasing straight of three letters and two different,
    /// non-overlapping pairs. (The forbidden letters never arise because `increment` skips them.)
    public func isValid(_ input: [String]) -> Bool {
        hasStraight(input) && hasNonOverlappingPairs(input)
    }

    /// Adds one to the password, treating it like an odometer whose digits run `a`…`z`
    /// (without `i`, `o`, `l`).
    public func increment(_ input: [String]) -> [String] {
        increment(input, index: input.count - 1)
    }

    /// Increments the letter at `index`, carrying into the letter on its left on wrap-around.
    public func increment(_ input: [String], index: Int) -> [String] {
        var password = input
        let letter = password[index]

        if letter == validIncrementCharacters.last {
            // `z` wraps to `a` and carries one place to the left.
            password[index] = validIncrementCharacters[0]
            if index > 0 {
                password = increment(password, index: index - 1)
            }
        } else if let position = validIncrementCharacters.firstIndex(of: letter) {
            password[index] = validIncrementCharacters[position + 1]
        }
        return password
    }

    /// Whether the password contains three consecutive letters in alphabetical order, like `abc`.
    public func hasStraight(_ input: [String]) -> Bool {
        guard input.count >= 3 else { return false }

        for i in 2..<input.count {
            let (a, b, c) = (input[i - 2], input[i - 1], input[i])
            // A straight can't start at `y` or `z`, as there aren't two letters after them.
            if let index = validCharacters.firstIndex(of: a), index + 2 < validCharacters.count,
               validCharacters[index + 1] == b, validCharacters[index + 2] == c {
                return true
            }
        }
        return false
    }

    /// Whether the password contains at least two different non-overlapping pairs of letters,
    /// like `aa` and `bb`.
    ///
    /// After finding a pair the scan jumps past it, so `aaa` counts as one pair rather than two.
    public func hasNonOverlappingPairs(_ input: [String]) -> Bool {
        var count = 0
        var index = 1

        while index < input.count {
            if input[index - 1] == input[index] {
                count += 1
                index += 1
            }
            index += 1
        }

        return count >= 2
    }
}
