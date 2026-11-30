import Foundation

/// A queue that always hands back the item with the **lowest** priority number first.
///
/// This is the structure behind Dijkstra's and A* path finding: enqueue each location with its cost
/// so far and the cheapest one is always processed next.
///
/// ```swift
/// let queue = PriorityQueue<String>()
/// queue.enqueue("slow", priority: 10)
/// queue.enqueue("fast", priority: 1)
/// queue.dequeue()   // "fast"
/// queue.dequeue()   // "slow"
/// queue.dequeue()   // nil
/// ```
///
/// Items with equal priority come out in no particular order. `PriorityQueue` is a class, so copies
/// share the same storage.
public class PriorityQueue<T: Hashable> {
    public init() {}
    private class QueueItem: Comparable {
        let item: T
        let priority: Int

        init(item: T, priority: Int) {
            self.item = item
            self.priority = priority
        }

        static func == (lhs: QueueItem, rhs: QueueItem) -> Bool {
            lhs.priority == rhs.priority
        }

        static func < (lhs: QueueItem, rhs: QueueItem) -> Bool {
            lhs.priority < rhs.priority
        }

        static func <= (lhs: QueueItem, rhs: QueueItem) -> Bool {
            lhs.priority <= rhs.priority
        }

        static func >= (lhs: QueueItem, rhs: QueueItem) -> Bool {
            lhs.priority >= rhs.priority
        }

        static func > (lhs: QueueItem, rhs: QueueItem) -> Bool {
            lhs.priority > rhs.priority
        }
    }
    private var queue = BinaryHeap<QueueItem>(comparator: <)

    /// Whether the queue has no items.
    public var isEmpty: Bool {
        queue.isEmpty
    }

    /// Adds `item`. The same item may be added more than once, for example with improved priorities.
    ///
    /// - Complexity: O(log n)
    public func enqueue(_ item: T, priority: Int) {
        queue.insert(QueueItem(item: item, priority: priority))
    }

    /// Removes and returns the item with the lowest priority, or `nil` if the queue is empty.
    ///
    /// - Complexity: O(log n)
    public func dequeue() -> T? {
        queue.pop()?.item
    }

    /// The items currently queued, in no particular order (not sorted by priority).
    public var queuedItems: [T] {
        queue.storage.map { $0.item }
    }
}

/// A binary heap: a collection that always gives back its "first" element quickly.
///
/// Which element counts as first is decided by `comparator`: it returns `true` when its first argument
/// should come out before the second. Use ``minHeap()`` or ``maxHeap()`` for the common cases.
///
/// ```swift
/// var heap = BinaryHeap<Int>.minHeap()
/// [5, 1, 4].forEach { heap.insert($0) }
/// heap.pop()    // 1
/// heap.peek()   // 4
/// ```
public struct BinaryHeap<Element> {
    public typealias Index = Int

    var storage: [Element]
    let comparator: (Element, Element) -> Bool

    /// The number of elements in the heap.
    public var count: Int {
        storage.count
    }

    /// Whether the heap has no elements.
    public var isEmpty: Bool {
        storage.isEmpty
    }

    /// Creates an empty heap. `comparator` returns `true` if its first argument should be removed first.
    public init(comparator: @escaping (Element, Element) -> Bool) {
        self.storage = []
        self.comparator = comparator
    }

    /// Inserts the given element into the `BinaryHeap`.
    ///
    /// - Complexity: O(log n)
    public mutating func insert(_ element: Element) {
        storage.append(element)
        siftUp(startingAt: lastStorageIndex)
    }

    /// Returns the first element in the `BinaryHeap`.
    ///
    /// - Complexity: O(1)
    public func peek() -> Element? {
        storage.first
    }

    /// Removes and returns the first element from the `BinaryHeap`.
    ///
    /// - Complexity: O(log n)
    public mutating func pop() -> Element? {
        delete(at: 0)
    }

    // MARK: - Internals

    /// Remove the item at the given index
    ///
    /// - Complexity: O(log n)
    private mutating func delete(at index: Index) -> Element? {
        guard storage.count > index else {
            return nil
        }

        guard storage.count > 1 else {
            // The element to remove is the only one we have
            return storage.removeLast()
        }

        storage.swapAt(index, lastStorageIndex)
        let removed = storage.removeLast()

        siftDown(startingAt: index)

        return removed
    }

    private mutating func siftUp(startingAt startIndex: Index) {
        var idx = startIndex

        // 1. Compare the element at idx to its parent.
        // 2. If they are not in the correct order:
        //    * Swap them
        //    * Go back to 1
        while idx > 0 && comparator(storage[idx], storage[parentIndex(of: idx)]) {
            let parentIdx = parentIndex(of: idx)
            storage.swapAt(idx, parentIdx)
            idx = parentIdx
        }
    }

    private mutating func siftDown(startingAt startIndex: Index) {
        var idx = startIndex

        // 1. Find which of the element at idx and its children (there may be one or two) should come first.
        // 2. If that isn't the element at idx:
        //    * Swap it with that child
        //    * Go back to 1
        while true {
            var first = idx
            let leftIdx = leftChildIndex(of: idx)
            let rightIdx = rightChildIndex(of: idx)

            if leftIdx < storage.count && comparator(storage[leftIdx], storage[first]) {
                first = leftIdx
            }
            if rightIdx < storage.count && comparator(storage[rightIdx], storage[first]) {
                first = rightIdx
            }

            guard first != idx else {
                // The heap is already in the correct order
                break
            }

            storage.swapAt(idx, first)
            idx = first
        }
    }

    // MARK: Index Helpers

    private var lastStorageIndex: Index {
        storage.endIndex - 1
    }

    private func parentIndex(of index: Index) -> Index {
        (index - 1) / 2
    }

    private func leftChildIndex(of index: Index) -> Index {
        index * 2 + 1
    }

    private func rightChildIndex(of index: Index) -> Index {
        index * 2 + 2
    }
}

// MARK: -

extension BinaryHeap {
    /// Creates a heap that orders elements by comparing the values at `keyPath`.
    ///
    /// ```swift
    /// var heap = BinaryHeap<String>(keyPath: \.count, comparator: <)
    /// heap.insert("ccc"); heap.insert("a")
    /// heap.pop()   // "a" (the shortest string)
    /// ```
    public init<Value>(keyPath: KeyPath<Element, Value>, comparator: @escaping (Value, Value) -> Bool) {
        self.init { lhs, rhs in
            comparator(lhs[keyPath: keyPath], rhs[keyPath: keyPath])
        }
    }
}

extension BinaryHeap where Element: Comparable {
    /// A heap that removes the smallest element first.
    public static func minHeap() -> Self {
        self.init(comparator: <)
    }

    /// A heap that removes the largest element first.
    public static func maxHeap() -> Self {
        self.init(comparator: >)
    }
}
