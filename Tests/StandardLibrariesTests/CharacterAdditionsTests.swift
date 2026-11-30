import StandardLibraries
import Testing

struct CharacterAdditionsTests {
    @Test func initFromSubstring() {
        #expect(Character("hello"[1, 1]) == "e")
        #expect(Character("hello".dropFirst(4)) == "o")
    }
}
