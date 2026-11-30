import StandardLibraries
import Testing

struct RegularExpressionTests {

    // MARK: matching

    @Test func match_readsCaptureGroups() throws {
        let expression = try RegularExpression(#"(\w+) would (gain|lose) (\d+) happiness"#)
        let match = try expression.match("Alice would gain 54 happiness")
        #expect(try match.string(at: 0) == "Alice")
        #expect(try match.string(at: 1) == "gain")
        #expect(try match.integer(at: 2) == 54)
        #expect(match.captureGroups.count == 3)
    }

    @Test func match_returnsTheFirstMatchAnywhereInTheString() throws {
        let match = try RegularExpression(#"(\d+)"#).match("abc 12 def 34")
        #expect(try match.integer(at: 0) == 12)
        #expect(String(match.string[match.range]) == "12")
    }

    @Test func match_throwsWhenThereIsNoMatch() throws {
        let expression = try RegularExpression(#"(\d+)"#)
        #expect(throws: RegularExpression.NoMatch.self) {
            try expression.match("no digits here")
        }
    }

    @Test func match_noMatchErrorKeepsTheInput() throws {
        let expression = try RegularExpression(#"(\d+)"#)
        do {
            _ = try expression.match("nothing")
            Issue.record("Expected a NoMatch error")
        } catch let error as RegularExpression.NoMatch {
            #expect(error.input == "nothing")
        }
    }

    @Test func initWithPatternLabel() throws {
        let expression = try RegularExpression(pattern: "(a)")
        #expect(expression.matches("a"))
    }

    @Test func invalidPattern_throws() {
        #expect(throws: (any Error).self) {
            try RegularExpression("(unclosed")
        }
    }

    @Test func patternCanBeAStringLiteral() throws {
        let pattern: RegularExpression.Pattern = "x(\\d)"
        let match = try RegularExpression(pattern).match("x7")
        #expect(try match.integer(at: 0) == 7)
    }

    // MARK: matches(_:)

    @Test func matches_isTrueWhenThePatternOccursAnywhere() throws {
        let expression = try RegularExpression(#"\d+"#)
        #expect(expression.matches("abc 123"))
        #expect(!expression.matches("abc"))
    }

    @Test func matches_withAnchorsRequiresTheWholeString() throws {
        let expression = try RegularExpression(#"^\d+$"#)
        #expect(expression.matches("123"))
        #expect(!expression.matches("12a"))
        #expect(!expression.matches("a12"))
    }

    // MARK: matches(in:)

    @Test func matchesIn_returnsEveryMatchInOrder() throws {
        let matches = try RegularExpression(#"(\d+)"#).matches(in: "10 apples, 3 pears, 250 plums")
        #expect(try matches.map { try $0.integer(at: 0) } == [10, 3, 250])
    }

    @Test func matchesIn_isEmptyWhenNothingMatches() throws {
        #expect(try RegularExpression(#"\d"#).matches(in: "none").isEmpty)
    }

    // MARK: capture group access

    @Test func character_readsASingleCharacter() throws {
        let match = try RegularExpression("([a-z])-([a-z])").match("q-z")
        #expect(try match.character(at: 0) == "q")
        #expect(try match.character(at: 1) == "z")
    }

    @Test func string_throwsOutOfBoundsForMissingGroups() throws {
        let match = try RegularExpression(#"(\d+)"#).match("42")
        #expect(throws: RegularExpression.OutOfBounds.self) {
            try match.string(at: 1)
        }
        #expect(throws: RegularExpression.OutOfBounds.self) {
            try match.string(at: -1)
        }
    }

    @Test func integer_throwsNotAnIntegerForNonNumbers() throws {
        let match = try RegularExpression(#"(\w+)"#).match("hello")
        #expect(throws: RegularExpression.NotAnInteger.self) {
            try match.integer(at: 0)
        }
    }

    @Test func integer_handlesNegativeNumbers() throws {
        let match = try RegularExpression(#"x=(-?\d+)"#).match("x=-15")
        #expect(try match.integer(at: 0) == -15)
    }

    @Test func captureGroups_skipGroupsThatDidNotParticipate() throws {
        // The optional first group doesn't take part, so the second group is at index 0.
        let match = try RegularExpression(#"(a)?(b)"#).match("b")
        #expect(match.captureGroups.count == 1)
        #expect(try match.string(at: 0) == "b")
    }

    @Test func captureGroup_descriptionIsTheCapturedText() throws {
        let match = try RegularExpression(#"(\d+)"#).match("abc 99")
        #expect(match.captureGroups[0].description == "99")
    }

    @Test func nonAsciiInput() throws {
        let match = try RegularExpression(#"(\w+)=(\d+)"#).match("héllo=5")
        #expect(try match.string(at: 0) == "héllo")
        #expect(try match.integer(at: 1) == 5)
    }
}
