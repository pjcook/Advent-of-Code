public extension String {
    /// The single character at integer offset `i`, as a `Substring`.
    ///
    /// Reading is clamped (see the range subscripts below), so an out-of-range
    /// offset gives an empty substring rather than trapping. Writing replaces that character
    /// and traps if `i` is out of range.
    ///
    /// ```swift
    /// var text = "hello"
    /// text[1]        // "e"
    /// text[1] = "a"  // text is now "hallo"
    /// ```
    subscript (i: Int) -> SubSequence {
        get {
            return self[i ..< i + 1]
        }
        set {
            let lower = index(startIndex, offsetBy: i)
            replaceSubrange(lower...lower, with: newValue)
        }
    }

    /// The string parsed as a base 2 number, or `nil` if it contains anything but `0` and `1`.
    ///
    /// ```swift
    /// "1010".binary   // 10
    /// "12".binary     // nil
    /// ```
    var binary: Int? {
        Int(self, radix: 2)
    }

    /// The number of positions at which the two strings have different characters.
    ///
    /// Only the first `min(count, other.count)` characters are compared.
    ///
    /// ```swift
    /// "karolin".hammingDistance(with: "kathrin")   // 3
    /// ```
    func hammingDistance(with other: String) -> Int {
        var count = 0
        for (a,b) in zip(self,other) {
            count += a == b ? 0 : 1
        }
        return count
    }

    /// Splits the string into consecutive pieces of `size` characters.
    ///
    /// Traps unless `size` is positive and divides the string's length exactly.
    ///
    /// ```swift
    /// "abcdef".chunked(size: 2)   // ["ab", "cd", "ef"]
    /// "".chunked(size: 3)         // []
    /// ```
    func chunked(size: Int) -> [String] {
        precondition(size > 0)
        precondition(count % size == 0)
        var output = [String]()
        var lower = startIndex

        while lower < endIndex {
            let upper = index(lower, offsetBy: size)
            output.append(String(self[lower ..< upper]))
            lower = upper
        }

        return output
    }
}

public extension StringProtocol {

    /// The number of characters. Same as `count`.
    var length: Int {
        return count
    }

    /// The `l` characters starting at integer offset `i`. Out-of-range offsets are clamped.
    ///
    /// ```swift
    /// "hello"[1, 3]   // "ell"
    /// ```
    subscript (i: Int, l: Int) -> SubSequence {
        return self[i ..< i + l]
    }

    /// Everything from integer offset `fromIndex` to the end.
    ///
    /// ```swift
    /// "hello".substring(fromIndex: 2)   // "llo"
    /// ```
    func substring(fromIndex: Int) -> SubSequence {
        return self[Swift.min(fromIndex, length) ..< length]
    }

    /// Everything before integer offset `toIndex`.
    ///
    /// ```swift
    /// "hello".substring(toIndex: 2)   // "he"
    /// ```
    func substring(toIndex: Int) -> SubSequence {
        return self[0 ..< Swift.max(0, toIndex)]
    }

    /// The characters in a range of integer offsets. The range is clamped to the string's bounds,
    /// so this never traps.
    ///
    /// ```swift
    /// "hello"[1..<3]    // "el"
    /// "hello"[3..<10]   // "lo"
    /// ```
    subscript (r: Range<Int>) -> SubSequence {
        let range = Range(uncheckedBounds: (lower: Swift.max(0, Swift.min(length, r.lowerBound)),
                                            upper: Swift.min(length, Swift.max(0, r.upperBound))))
        let start = index(startIndex, offsetBy: range.lowerBound)
        let end = index(start, offsetBy: range.upperBound - range.lowerBound)
        return self[start ..< end]
    }

    /// The characters in a closed range of integer offsets. The range is clamped to the string's
    /// bounds, so this never traps.
    ///
    /// ```swift
    /// "hello"[1...3]    // "ell"
    /// "hello"[3...10]   // "lo"
    /// ```
    subscript (r: ClosedRange<Int>) -> SubSequence {
        self[r.lowerBound ..< r.upperBound + 1]
    }

    /// The string left-padded with `character` to at least `length` characters.
    ///
    /// A string that is already long enough is returned unchanged.
    ///
    /// ```swift
    /// "7".pad(to: 3)                // "007"
    /// "7".pad(to: 3, with: " ")     // "  7"
    /// "1234".pad(to: 2)             // "1234"
    /// ```
    func pad(to length: Int, with character: Character = "0") -> String {
        return String(repeating: character, count: Swift.max(0, length - self.count)) + self
    }
}

/// The lowercase English alphabet in a few convenient forms.
public enum Alphabet {
    /// `"abcdefghijklmnopqrstuvwxyz"`
    public static let letters = "abcdefghijklmnopqrstuvwxyz"
    /// The lowercase letters as an array of characters, so they can be indexed by offset.
    public static let lettersList: [Character] = ["a", "b", "c", "d", "e", "f", "g", "h", "i", "j", "k", "l", "m", "n", "o", "p", "q", "r", "s", "t", "u", "v", "w", "x", "y", "z"]
    /// `"ABCDEFGHIJKLMNOPQRSTUVWXYZ"`
    public static var Uppercased: String { letters.uppercased() }
    /// The uppercase letters as an array of characters.
    public static var lettersUppercasedList: [Character] { lettersList.map({ Character($0.uppercased()) }) }
}

public extension String {
    /// The character offsets of each non-overlapping occurrence of `occurrence`.
    ///
    /// After a match the search resumes after the end of that match, so overlapping
    /// occurrences are not reported.
    ///
    /// ```swift
    /// "abcabc".indices(of: "bc")   // [1, 4]
    /// "aaaa".indices(of: "aa")     // [0, 2]
    /// ```
    func indices(of occurrence: String) -> [Int] {
        var indices = [Int]()
        var position = startIndex
        while let range = range(of: occurrence, range: position..<endIndex) {
            let i = distance(from: startIndex,
                             to: range.lowerBound)
            indices.append(i)
            let offset = occurrence.distance(from: occurrence.startIndex,
                                             to: occurrence.endIndex) - 1
            guard let after = index(range.lowerBound,
                                    offsetBy: offset,
                                    limitedBy: endIndex) else {
                break
            }
            position = index(after: after)
        }
        return indices
    }

    /// The string ranges of each non-overlapping occurrence of `searchString`.
    ///
    /// ```swift
    /// let text = "abcabc"
    /// text.ranges(of: "bc").map { text[$0] }   // ["bc", "bc"]
    /// ```
    func ranges(of searchString: String) -> [Range<String.Index>] {
        let _indices = indices(of: searchString)
        let count = searchString.count
        return _indices.map({ index(startIndex, offsetBy: $0)..<index(startIndex, offsetBy: $0+count) })
    }

    /// The "Knot Hash" of the string, as 32 lowercase hexadecimal characters.
    ///
    /// The characters' ASCII codes are used as the sequence of lengths (with the standard suffix
    /// `17, 31, 73, 47, 23` added). 64 rounds of knot-tying are run over a circular list of 0...255,
    /// and the result is reduced to 16 bytes by XOR. Only ASCII text is supported.
    ///
    /// ```swift
    /// "".knotHash()         // "a2582a3a0e66e6e86e3812dcb672a272"
    /// "1,2,3".knotHash()    // "3efbe78a8d82f29979031a4aa0b16a9d"
    /// ```
    func knotHash() -> String {
        let lengths = (self.map { $0.asciiValue! } + [17, 31, 73, 47, 23]).compactMap(Int.init)

        var skipSize = 0
        var i = 0
        var list = Array(0...255)

        for _ in 0..<64 {
            for l in lengths {
                if i + l < list.count {
                    list.replaceSubrange(i..<i+l, with: list[i..<i+l].reversed())
                } else {
                    let remainder = l + i - list.count
                    let reversed = Array(Array(list[i...] + list[..<remainder]).reversed())
                    let remainderIndex = (reversed.count - remainder)
                    list.replaceSubrange(i..., with: reversed[..<remainderIndex])
                    list.replaceSubrange(..<remainder, with: reversed[remainderIndex...])
                }
                i += skipSize + l
                i = i % list.count
                skipSize += 1
            }
        }

        var denseHash = [Int]()
        i = 0
        var subset = [Int]()
        while i < list.count {
            subset.append(list[i])
            i += 1
            if i % 16 == 0 {
                denseHash.append(subset[1...].reduce(subset[0], { $0 ^ $1 }))
                subset = []
            }
        }

        return denseHash.map({ String($0, radix: 16).pad(to: 2) }).joined()
    }
}
