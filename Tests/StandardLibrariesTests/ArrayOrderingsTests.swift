import StandardLibraries
import Testing

struct ArrayOrderingsTests {

    private func orderings<T>(of array: [T]) -> [[T]] {
        var results = [[T]]()
        array.forEachOrdering { results.append($0) }
        return results
    }

    @Test func forEachOrdering_emptyArrayHasOneEmptyOrdering() {
        #expect(orderings(of: [Int]()) == [[]])
    }

    @Test func forEachOrdering_singleElement() {
        #expect(orderings(of: [1]) == [[1]])
    }

    @Test func forEachOrdering_threeElementsGivesAllSixOrderings() {
        let results = Set(orderings(of: [1, 2, 3]))
        #expect(results == [[1, 2, 3], [1, 3, 2], [2, 1, 3], [2, 3, 1], [3, 1, 2], [3, 2, 1]])
    }

    @Test(arguments: [(4, 24), (5, 120), (6, 720)])
    func forEachOrdering_producesFactorialCountWithNoDuplicates(size: Int, factorial: Int) {
        let results = orderings(of: Array(0..<size))
        #expect(results.count == factorial)
        #expect(Set(results).count == factorial)
    }

    @Test func forEachOrdering_firstOrderingIsTheOriginal() {
        #expect(orderings(of: ["a", "b", "c"]).first == ["a", "b", "c"])
    }

    @Test func forEachOrdering_repeatedValuesAreTreatedAsDistinct() {
        #expect(orderings(of: [1, 1, 2]).count == 6)
    }

    @Test func forEachOrdering_rethrowsErrorsFromBody() {
        struct Stop: Error {}
        #expect(throws: Stop.self) {
            try [1, 2, 3].forEachOrdering { _ in throw Stop() }
        }
    }
}
