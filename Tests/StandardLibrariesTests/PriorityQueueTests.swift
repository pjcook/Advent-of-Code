import StandardLibraries
import Testing

struct PriorityQueueTests {

    @Test func dequeue_returnsLowestPriorityFirst() {
        let queue = PriorityQueue<String>()
        queue.enqueue("slow", priority: 10)
        queue.enqueue("fast", priority: 1)
        queue.enqueue("medium", priority: 5)

        #expect(queue.dequeue() == "fast")
        #expect(queue.dequeue() == "medium")
        #expect(queue.dequeue() == "slow")
        #expect(queue.dequeue() == nil)
    }

    @Test func dequeue_manyItemsComeOutInPriorityOrder() {
        let queue = PriorityQueue<Int>()
        let priorities = [7, 3, 9, 1, 8, 2, 6, 4, 5, 0]
        priorities.forEach { queue.enqueue($0, priority: $0) }

        var dequeued = [Int]()
        while let item = queue.dequeue() {
            dequeued.append(item)
        }
        #expect(dequeued == Array(0...9))
    }

    @Test func isEmpty_reflectsContents() {
        let queue = PriorityQueue<Int>()
        #expect(queue.isEmpty)
        queue.enqueue(1, priority: 1)
        #expect(!queue.isEmpty)
        _ = queue.dequeue()
        #expect(queue.isEmpty)
    }

    @Test func sameItemCanBeQueuedTwice() {
        let queue = PriorityQueue<String>()
        queue.enqueue("a", priority: 5)
        queue.enqueue("a", priority: 2)
        #expect(queue.dequeue() == "a")
        #expect(queue.dequeue() == "a")
        #expect(queue.dequeue() == nil)
    }

    @Test func queuedItems_containsEverythingQueued() {
        let queue = PriorityQueue<Int>()
        [3, 1, 2].forEach { queue.enqueue($0, priority: $0) }
        #expect(Set(queue.queuedItems) == [1, 2, 3])
    }
}
