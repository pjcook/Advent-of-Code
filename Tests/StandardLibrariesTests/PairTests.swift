import StandardLibraries
import Testing

struct PairTests {
    @Test func bothInitializersAgree() {
        #expect(Pair(1, 2) == Pair(a: 1, b: 2))
    }

    @Test func orderMatters() {
        #expect(Pair(1, 2) != Pair(2, 1))
    }

    @Test func worksAsSetMember() {
        var seen = Set<Pair<String>>()
        seen.insert(Pair("aq", "vc"))
        seen.insert(Pair("aq", "vc"))
        #expect(seen.count == 1)
        #expect(seen.contains(Pair(a: "aq", b: "vc")))
    }
}
