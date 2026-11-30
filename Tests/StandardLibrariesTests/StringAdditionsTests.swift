import StandardLibraries
import Testing

struct StringAdditionsTests {

    // MARK: subscripts

    @Test func intSubscript_readsOneCharacter() {
        let text: String = "hello"
        #expect(text[1] == "e")
        #expect(text[0] == "h")
        #expect(text[4] == "o")
    }

    @Test func intSubscript_outOfRangeIsEmpty() {
        let text: String = "hello"
        #expect(text[10].isEmpty)
    }

    @Test func intSubscript_canReplaceACharacter() {
        var text = "hello"
        text[1] = "a"
        #expect(text == "hallo")
    }

    @Test func offsetAndLengthSubscript() {
        let text: String = "hello"
        #expect(text[1, 3] == "ell")
        #expect(text[3, 10] == "lo")
    }

    @Test func rangeSubscript_isClamped() {
        let text: String = "hello"
        #expect(text[1..<3] == "el")
        #expect(text[3..<10] == "lo")
        #expect(text[-3..<2] == "he")
        #expect(text[10..<12].isEmpty)
    }

    @Test func closedRangeSubscript_isClamped() {
        let text: String = "hello"
        #expect(text[1...3] == "ell")
        #expect(text[3...10] == "lo")
        #expect(text[-2...1] == "he")
        #expect("abc"[0...3] == "abc")
        #expect("abc"[0...2] == "abc")
    }

    @Test func substringFromAndTo() {
        let text: String = "hello"
        #expect(text.substring(fromIndex: 2) == "llo")
        #expect(text.substring(toIndex: 2) == "he")
        #expect(text.substring(fromIndex: 10).isEmpty)
        #expect(text.substring(toIndex: 10) == "hello")
        #expect(text.substring(toIndex: -1).isEmpty)
    }

    @Test func subscripts_workOnSubstrings() {
        let sub = "hello world".dropFirst(6)
        #expect(sub.length == 5)
        #expect(sub.substring(toIndex: 3) == "wor")
    }

    @Test func length_isCharacterCount() {
        #expect("hello".length == 5)
        #expect("".length == 0)
    }

    // MARK: numbers and padding

    @Test func binary_parsesBase2() {
        #expect("1010".binary == 10)
        #expect("0".binary == 0)
        #expect("12".binary == nil)
        #expect("".binary == nil)
    }

    @Test func pad_padsOnTheLeft() {
        #expect("7".pad(to: 3) == "007")
        #expect("7".pad(to: 3, with: " ") == "  7")
        #expect("abc".pad(to: 3) == "abc")
    }

    @Test func pad_shorterThanStringIsUnchanged() {
        #expect("1234".pad(to: 2) == "1234")
    }

    // MARK: comparing and splitting

    @Test func hammingDistance_countsDifferences() {
        #expect("karolin".hammingDistance(with: "kathrin") == 3)
        #expect("abc".hammingDistance(with: "abc") == 0)
        #expect("1011101".hammingDistance(with: "1001001") == 2)
    }

    @Test func hammingDistance_comparesOnlyTheCommonLength() {
        #expect("abcdef".hammingDistance(with: "abx") == 1)
    }

    @Test func chunked_splitsEvenly() {
        #expect("abcdef".chunked(size: 2) == ["ab", "cd", "ef"])
        #expect("abcdef".chunked(size: 3) == ["abc", "def"])
        #expect("abcdef".chunked(size: 6) == ["abcdef"])
        #expect("abcdef".chunked(size: 1).count == 6)
    }

    @Test func chunked_emptyString() {
        #expect("".chunked(size: 3).isEmpty)
    }

    // MARK: searching

    @Test func indices_ofOccurrences() {
        #expect("abcabc".indices(of: "bc") == [1, 4])
        #expect("abcabc".indices(of: "a") == [0, 3])
        #expect("abc".indices(of: "z").isEmpty)
    }

    @Test func indices_doNotOverlap() {
        #expect("aaaa".indices(of: "aa") == [0, 2])
        #expect("aaa".indices(of: "aa") == [0])
    }

    @Test func ranges_matchTheIndices() {
        let text = "abcabc"
        #expect(text.ranges(of: "bc").map { String(text[$0]) } == ["bc", "bc"])
        #expect(text.ranges(of: "z").isEmpty)
    }

    // MARK: alphabet

    @Test func alphabet() {
        #expect(Alphabet.letters.count == 26)
        #expect(Alphabet.lettersList.count == 26)
        #expect(Alphabet.lettersList.first == "a")
        #expect(Alphabet.lettersList.last == "z")
        #expect(Alphabet.Uppercased == "ABCDEFGHIJKLMNOPQRSTUVWXYZ")
        #expect(Alphabet.lettersUppercasedList.first == "A")
        #expect(String(Alphabet.lettersList) == Alphabet.letters)
    }

    // MARK: knot hash

    @Test(arguments: [
        ("", "a2582a3a0e66e6e86e3812dcb672a272"),
        ("AoC 2017", "33efeb34ea91902bb2f59c9920caa6cd"),
        ("1,2,3", "3efbe78a8d82f29979031a4aa0b16a9d"),
        ("1,2,4", "63960835bcdc130f0b66d7ff4f6a5a8e"),
    ])
    func knotHash_knownValues(input: String, expected: String) {
        #expect(input.knotHash() == expected)
    }
}
