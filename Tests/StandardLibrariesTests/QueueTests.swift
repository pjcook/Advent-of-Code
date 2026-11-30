import StandardLibraries
import Testing

struct QueueTests {

    @Test func dequeue_returnsItemsInInsertionOrder() {
        var queue = Queue<Int>()
        queue.enqueue(1)
        queue.enqueue(2)
        queue.enqueue(3)

        #expect(queue.dequeue() == 1)
        #expect(queue.dequeue() == 2)
        #expect(queue.dequeue() == 3)
    }

    @Test func dequeue_onEmptyQueueReturnsNil() {
        var queue = Queue<Int>()
        #expect(queue.dequeue() == nil)
        #expect(queue.first == nil)
    }

    @Test func countAndIsEmpty_trackContents() {
        var queue: Queue = ["a", "b"]
        #expect(queue.count == 2)
        #expect(!queue.isEmpty)

        queue.dequeue()
        #expect(queue.count == 1)

        queue.dequeue()
        #expect(queue.isEmpty)
    }

    @Test func first_peeksWithoutRemoving() {
        var queue: Queue = [10, 20]
        #expect(queue.first == 10)
        #expect(queue.count == 2)

        queue.dequeue()
        #expect(queue.first == 20)
    }

    @Test func enqueueContentsOf_appendsInOrder() {
        var queue: Queue = [1]
        queue.enqueue(contentsOf: [2, 3, 4])

        var drained = [Int]()
        while let item = queue.dequeue() { drained.append(item) }
        #expect(drained == [1, 2, 3, 4])
    }

    @Test func interleavedUseSurvivesCompaction() {
        var queue = Queue<Int>()
        var expected = 0
        var next = 0

        // Enqueue two for every one dequeued so the head index passes the compaction threshold repeatedly.
        for _ in 0..<500 {
            queue.enqueue(next); next += 1
            queue.enqueue(next); next += 1
            #expect(queue.dequeue() == expected)
            expected += 1
        }

        #expect(queue.count == 500)
        while let item = queue.dequeue() {
            #expect(item == expected)
            expected += 1
        }
        #expect(expected == 1000)
    }

    @Test func canBeReusedAfterDrainingCompletely() {
        var queue: Queue = Array(0..<100).reduce(into: Queue<Int>()) { $0.enqueue($1) }
        while queue.dequeue() != nil {}

        queue.enqueue(7)
        #expect(queue.dequeue() == 7)
        #expect(queue.isEmpty)
    }
}
