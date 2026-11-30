import StandardLibraries
import Testing

struct LinkedListTests {

    private func makeList(_ values: [Int]) -> LinkedList<Int> {
        var list = LinkedList<Int>()
        values.forEach { list.append($0) }
        return list
    }

    // MARK: basics

    @Test func newList_isEmpty() {
        let list = LinkedList<Int>()
        #expect(list.isEmpty)
        #expect(list.head == nil)
        #expect(list.tail == nil)
        #expect(list.description == "Empty list")
    }

    @Test func push_addsToFront() {
        var list = LinkedList<Int>()
        list.push(1)
        list.push(2)
        list.push(3)
        #expect(Array(list) == [3, 2, 1])
        #expect(list.head?.value == 3)
        #expect(list.tail?.value == 1)
    }

    @Test func append_addsToBack() {
        let list = makeList([1, 2, 3])
        #expect(Array(list) == [1, 2, 3])
        #expect(list.head?.value == 1)
        #expect(list.tail?.value == 3)
    }

    @Test func pop_removesFromFront() {
        var list = makeList([1, 2, 3])
        #expect(list.pop() == 1)
        #expect(Array(list) == [2, 3])
        #expect(list.pop() == 2)
        #expect(list.pop() == 3)
        #expect(list.pop() == nil)
        #expect(list.isEmpty)
        #expect(list.tail == nil)
    }

    @Test func removeLast_removesFromBack() {
        var list = makeList([1, 2, 3])
        #expect(list.removeLast() == 3)
        #expect(Array(list) == [1, 2])
        #expect(list.tail?.value == 2)
        #expect(list.removeLast() == 2)
        #expect(list.removeLast() == 1)
        #expect(list.removeLast() == nil)
        #expect(list.isEmpty)
    }

    @Test func appendAfterRemoveLast_keepsTailCorrect() {
        var list = makeList([1, 2, 3])
        list.removeLast()
        list.append(9)
        #expect(Array(list) == [1, 2, 9])
    }

    // MARK: lookup

    @Test func nodeAtIndex() {
        let list = makeList([10, 20, 30])
        #expect(list.node(at: 0)?.value == 10)
        #expect(list.node(at: 2)?.value == 30)
        #expect(list.node(at: 3) == nil)
    }

    @Test func nodeWithValue_findsFirstMatch() {
        let list = makeList([1, 2, 3])
        #expect(list.node(with: 1)?.value == 1)
        #expect(list.node(with: 3)?.value == 3)
        #expect(list.node(with: 4) == nil)
    }

    @Test func nodeWithValue_findsValueAfterADuplicateOfTheHead() {
        let list = makeList([1, 2, 1, 3])
        #expect(list.node(with: 3)?.value == 3)
    }

    // MARK: insert / remove after

    @Test func insertAfter_headNode() throws {
        var list = makeList([1, 3])
        let head = try #require(list.node(at: 0))
        list.insert(2, after: head)
        #expect(Array(list) == [1, 2, 3])
    }

    @Test func insertAfter_middleNode() throws {
        var list = makeList([1, 2, 4])
        let middle = try #require(list.node(at: 1))
        list.insert(3, after: middle)
        #expect(Array(list) == [1, 2, 3, 4])
    }

    @Test func insertAfter_tailNode_updatesTail() throws {
        var list = makeList([1, 2])
        let tail = try #require(list.tail)
        let inserted = list.insert(3, after: tail)
        #expect(Array(list) == [1, 2, 3])
        #expect(list.tail === inserted)
        list.append(4)
        #expect(Array(list) == [1, 2, 3, 4])
    }

    @Test func insertAfter_nodeReturnedFromPush() {
        var list = LinkedList<Int>()
        let node = list.push(1)
        list.insert(2, after: node)
        #expect(Array(list) == [1, 2])
    }

    @Test func removeAfter_middleNode() throws {
        var list = makeList([1, 2, 3, 4])
        let node = try #require(list.node(at: 1))
        #expect(list.remove(after: node) == 3)
        #expect(Array(list) == [1, 2, 4])
    }

    @Test func removeAfter_secondToLastNode_updatesTail() throws {
        var list = makeList([1, 2, 3])
        let node = try #require(list.node(at: 1))
        #expect(list.remove(after: node) == 3)
        #expect(Array(list) == [1, 2])
        #expect(list.tail?.value == 2)
        list.append(5)
        #expect(Array(list) == [1, 2, 5])
    }

    @Test func removeAfter_tailNode_returnsNil() throws {
        var list = makeList([1, 2])
        let tail = try #require(list.tail)
        #expect(list.remove(after: tail) == nil)
        #expect(Array(list) == [1, 2])
    }

    // MARK: value semantics

    @Test func copiesAreIndependent() {
        let original = makeList([1, 2, 3])
        var copy = original
        copy.append(4)
        copy.pop()
        #expect(Array(original) == [1, 2, 3])
        #expect(Array(copy) == [2, 3, 4])
    }

    @Test func insertingIntoCopy_doesNotChangeOriginal() throws {
        let original = makeList([1, 3])
        var copy = original
        let head = try #require(copy.node(at: 0))
        copy.insert(2, after: head)
        #expect(Array(original) == [1, 3])
        #expect(Array(copy) == [1, 2, 3])
    }

    @Test func removingFromCopy_doesNotChangeOriginal() throws {
        let original = makeList([1, 2, 3])
        var copy = original
        let head = try #require(copy.node(at: 0))
        #expect(copy.remove(after: head) == 2)
        #expect(Array(original) == [1, 2, 3])
        #expect(Array(copy) == [1, 3])
    }

    // MARK: Collection

    @Test func collectionConformance() {
        let list = makeList([5, 6, 7])
        #expect(list.count == 3)
        #expect(list.first == 5)
        #expect(list.map { $0 * 2 } == [10, 12, 14])
        #expect(list.contains(6))
    }

    @Test func emptyCollection() {
        let list = LinkedList<Int>()
        #expect(list.count == 0)
        #expect(list.first == nil)
        #expect(Array(list).isEmpty)
    }

    // MARK: description

    @Test func description_showsChain() {
        #expect(makeList([1, 2, 3]).description == "1 -> 2 -> 3")
        #expect(makeList([1]).description == "1")
    }
}
