/// A first-in, first-out queue with O(1) amortised `enqueue` and `dequeue`.
///
/// Breadth-first searches and simulations often use `Array.removeFirst()` as a queue, but that
/// shifts every remaining element and costs O(n) per call. `Queue` keeps a moving head index
/// instead, and only compacts its storage once at least half of it has been consumed.
///
/// ```swift
/// var queue: Queue = [1, 2]
/// queue.enqueue(3)
/// queue.dequeue()   // 1
/// queue.dequeue()   // 2
/// queue.dequeue()   // 3
/// queue.dequeue()   // nil
/// ```
///
/// Unlike ``PriorityQueue``, which orders items by priority, `Queue` returns items strictly in the
/// order they were added.
public struct Queue<Element> {
    private var storage: [Element?] = []
    private var head = 0

    /// Creates an empty queue.
    public init() {}

    /// The number of items waiting in the queue.
    public var count: Int { storage.count - head }

    /// Whether the queue has no items waiting.
    public var isEmpty: Bool { count == 0 }

    /// The item that `dequeue()` would return next, without removing it.
    public var first: Element? { head < storage.count ? storage[head] : nil }

    /// Adds an item to the back of the queue.
    public mutating func enqueue(_ element: Element) {
        storage.append(element)
    }

    /// Adds every item of `elements` to the back of the queue, preserving their order.
    public mutating func enqueue<S: Sequence>(contentsOf elements: S) where S.Element == Element {
        storage.append(contentsOf: elements.lazy.map { Optional($0) })
    }

    /// Removes and returns the item at the front of the queue, or `nil` if the queue is empty.
    @discardableResult
    public mutating func dequeue() -> Element? {
        guard head < storage.count, let element = storage[head] else { return nil }

        // Release the reference now so large elements aren't kept alive until compaction.
        storage[head] = nil
        head += 1

        // Compact once at least half the buffer is dead space so memory stays proportional to `count`.
        if head > 32 && head * 2 >= storage.count {
            storage.removeFirst(head)
            head = 0
        }
        return element
    }
}

extension Queue: ExpressibleByArrayLiteral {
    /// Creates a queue containing `elements`, with the first element at the front.
    public init(arrayLiteral elements: Element...) {
        storage = elements
    }
}
