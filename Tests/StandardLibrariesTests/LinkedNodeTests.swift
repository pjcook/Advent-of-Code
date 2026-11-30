import StandardLibraries
import Testing

struct LinkedNodeTests {
    @Test func singlyLinkedNodes() {
        let first = LinkedNode(value: 1)
        let second = LinkedNode(value: 2)
        first.next = second
        #expect(first.next?.value == 2)
        #expect(second.next == nil)
    }

    @Test func doublyLinkedNodes() {
        let first = DoubleLinkedNode(value: "a")
        let second = DoubleLinkedNode(value: "b")
        first.next = second
        second.previous = first
        #expect(first.next?.value == "b")
        #expect(second.previous?.value == "a")
        #expect(first.previous == nil)
    }
}
