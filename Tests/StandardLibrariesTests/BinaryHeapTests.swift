import StandardLibraries
import Testing

struct BinaryHeapTests {

    @Test func minHeap_popsInAscendingOrder() {
        var heap = BinaryHeap<Int>.minHeap()
        [5, 1, 4, 2, 3].forEach { heap.insert($0) }

        var popped = [Int]()
        while let value = heap.pop() {
            popped.append(value)
        }
        #expect(popped == [1, 2, 3, 4, 5])
    }

    @Test func maxHeap_popsInDescendingOrder() {
        var heap = BinaryHeap<Int>.maxHeap()
        [5, 1, 4, 2, 3].forEach { heap.insert($0) }

        var popped = [Int]()
        while let value = heap.pop() {
            popped.append(value)
        }
        #expect(popped == [5, 4, 3, 2, 1])
    }

    /// With three elements, popping leaves a root that has a left child but no right child.
    @Test func pop_withOnlyALeftChild_keepsHeapOrder() {
        var heap = BinaryHeap<Int>.minHeap()
        [1, 2, 3].forEach { heap.insert($0) }

        #expect(heap.pop() == 1)
        #expect(heap.pop() == 2)
        #expect(heap.pop() == 3)
        #expect(heap.pop() == nil)
    }

    @Test func pop_matchesSorting_forManyInsertionOrders() {
        // Every permutation of 0...5 must come out sorted.
        func permutations(_ values: [Int]) -> [[Int]] {
            guard values.count > 1 else { return [values] }
            return values.indices.flatMap { index -> [[Int]] in
                var rest = values
                let head = rest.remove(at: index)
                return permutations(rest).map { [head] + $0 }
            }
        }

        for order in permutations([0, 1, 2, 3, 4, 5]) {
            var heap = BinaryHeap<Int>.minHeap()
            order.forEach { heap.insert($0) }
            var popped = [Int]()
            while let value = heap.pop() {
                popped.append(value)
            }
            #expect(popped == [0, 1, 2, 3, 4, 5], "insertion order \(order)")
        }
    }

    @Test func peek_returnsFirstWithoutRemoving() {
        var heap = BinaryHeap<Int>.minHeap()
        [3, 1, 2].forEach { heap.insert($0) }
        #expect(heap.peek() == 1)
        #expect(heap.count == 3)
    }

    @Test func emptyHeap() {
        var heap = BinaryHeap<Int>.minHeap()
        #expect(heap.isEmpty)
        #expect(heap.count == 0)
        #expect(heap.peek() == nil)
        #expect(heap.pop() == nil)
    }

    @Test func duplicates_areAllReturned() {
        var heap = BinaryHeap<Int>.minHeap()
        [2, 1, 2, 1].forEach { heap.insert($0) }
        var popped = [Int]()
        while let value = heap.pop() {
            popped.append(value)
        }
        #expect(popped == [1, 1, 2, 2])
    }

    @Test func keyPathInitializer_ordersByProperty() {
        var heap = BinaryHeap<String>(keyPath: \.count, comparator: <)
        ["ccc", "a", "bb"].forEach { heap.insert($0) }
        #expect(heap.pop() == "a")
        #expect(heap.pop() == "bb")
        #expect(heap.pop() == "ccc")
    }

    @Test func customComparator() {
        var heap = BinaryHeap<Int> { $0 % 10 < $1 % 10 }
        [19, 21, 33, 40].forEach { heap.insert($0) }
        #expect(heap.pop() == 40)
        #expect(heap.pop() == 21)
    }
}
