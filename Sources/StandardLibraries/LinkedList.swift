import Foundation

/// A singly linked list with value semantics.
///
/// Pushing, appending and popping are O(1) (except ``removeLast()``, which is O(n)), and inserting or
/// removing after a node you already hold is O(1). Copying a list is cheap: the nodes are only copied when
/// one of the copies is next changed, so changes to a copy never affect the original.
///
/// ```swift
/// var list = LinkedList<Int>()
/// list.append(1)
/// list.append(3)
/// list.insert(2, after: list.node(at: 0)!)
/// Array(list)     // [1, 2, 3]
/// list.pop()      // 1
/// ```
///
/// `LinkedList` is a `Collection`, so `for … in`, `map`, `count` and the rest work as usual.
///
/// - Important: ``Node``s are reference types. Change a node's `value` directly and the change is seen by
///   every list that shares that node. Nodes you pass to ``insert(_:after:)`` or ``remove(after:)`` must belong
///   to the list you call them on.
public struct LinkedList<Value> {
    /// One element of the list and a link to the next.
    public class Node {
        public var value: Value
        public var next: Node?

        public init(value: Value, next: Node? = nil) {
            self.value = value
            self.next = next
        }
    }

    /// The first node, or `nil` if the list is empty.
    public var head: Node?
    /// The last node, or `nil` if the list is empty.
    public var tail: Node?

    /// Creates an empty list.
    public init() {}

    /// Whether the list has no nodes.
    public var isEmpty: Bool {
        head == nil
    }

    /// Adds `value` at the front.
    ///
    /// - Returns: The new node.
    /// - Complexity: O(1)
    @discardableResult
    public mutating func push(_ value: Value) -> Node {
        makeNodesUnique()
        head = Node(value: value, next: head)
        if tail == nil {
            tail = head
        }
        return head!
    }

    /// Adds `value` at the back.
    ///
    /// - Returns: The new node.
    /// - Complexity: O(1)
    @discardableResult
    public mutating func append(_ value: Value) -> Node {
        makeNodesUnique()
        guard !isEmpty else {
            return push(value)
        }
        tail!.next = Node(value: value)
        tail = tail!.next
        return tail!
    }

    /// The node at a zero-based position, or `nil` if the list is shorter than that.
    ///
    /// - Complexity: O(n)
    public func node(at index: Int) -> Node? {
        var currentNode = head
        var currentIndex = 0
        while currentNode != nil && currentIndex < index {
            currentNode = currentNode!.next
            currentIndex += 1
        }
        return currentNode
    }

    /// The first node holding `value`, or `nil` if there isn't one.
    ///
    /// - Complexity: O(n)
    public func node(with value: Value) -> Node? where Value: Equatable {
        var currentNode = head
        while let node = currentNode {
            if node.value == value {
                return node
            }
            currentNode = node.next
        }
        return nil
    }

    /// Inserts `value` straight after `node`.
    ///
    /// - Parameter node: A node in this list.
    /// - Returns: The new node.
    /// - Complexity: O(1)
    @discardableResult
    public mutating func insert(_ value: Value, after node: Node) -> Node {
        guard let node = makeNodesUnique(keeping: node) else {
            preconditionFailure("The node must belong to this list")
        }
        let newNode = Node(value: value, next: node.next)
        node.next = newNode
        if node === tail {
            tail = newNode
        }
        return newNode
    }

    /// Removes and returns the first value, or `nil` if the list is empty.
    ///
    /// - Complexity: O(1)
    @discardableResult
    public mutating func pop() -> Value? {
        makeNodesUnique()
        defer {
            head = head?.next
            if isEmpty {
                tail = nil
            }
        }
        return head?.value
    }

    /// Removes and returns the last value, or `nil` if the list is empty.
    ///
    /// - Complexity: O(n), because a singly linked list has to walk to find the second-to-last node.
    @discardableResult
    public mutating func removeLast() -> Value? {
        makeNodesUnique()
        guard let head = head else {
            return nil
        }
        guard head.next != nil else {
            return pop()
        }
        var prev = head
        var current = head
        while let next = current.next {
            prev = current
            current = next
        }
        prev.next = nil
        tail = prev
        return current.value
    }

    /// Removes the node straight after `node` and returns its value, or `nil` if `node` is the last one.
    ///
    /// - Parameter node: A node in this list.
    /// - Complexity: O(1)
    @discardableResult
    public mutating func remove(after node: Node) -> Value? {
        guard let node = makeNodesUnique(keeping: node) else {
            preconditionFailure("The node must belong to this list")
        }
        guard let removed = node.next else {
            return nil
        }
        if removed === tail {
            tail = node
        }
        node.next = removed.next
        return removed.value
    }

    /// Copy-on-write: if another list shares these nodes, copies them so this list can be changed safely.
    ///
    /// Because the copy contains different node objects, a `node` that belongs to the old chain is replaced by
    /// the node at the same position in the new one. Returns `node` unchanged when nothing needed copying, and
    /// `nil` if `node` was given but isn't in this list.
    @discardableResult
    private mutating func makeNodesUnique(keeping node: Node? = nil) -> Node? {
        guard !isKnownUniquelyReferenced(&head) else {
            return node
        }
        guard var oldNode = head else {
            return node
        }

        let newHead = Node(value: oldNode.value)
        var newNode = newHead
        var equivalentNode: Node? = oldNode === node ? newHead : nil

        while let nextOldNode = oldNode.next {
            let copy = Node(value: nextOldNode.value)
            newNode.next = copy
            newNode = copy
            if nextOldNode === node {
                equivalentNode = copy
            }
            oldNode = nextOldNode
        }

        head = newHead
        tail = newNode
        return equivalentNode
    }
}

extension LinkedList.Node: CustomStringConvertible {
    /// The values from this node to the end, such as `"1 -> 2 -> 3"`.
    public var description: String {
        var parts = ["\(value)"]
        var current = next
        while let node = current {
            parts.append("\(node.value)")
            current = node.next
        }
        return parts.joined(separator: " -> ")
    }
}

/// Nodes compare by value only; the links are ignored.
extension LinkedList.Node: Equatable where Value: Equatable {
    public static func == (lhs: LinkedList.Node, rhs: LinkedList.Node) -> Bool {
        lhs.value == rhs.value
    }
}

extension LinkedList: CustomStringConvertible {
    /// The values joined by arrows, such as `"1 -> 2 -> 3"`, or `"Empty list"`.
    public var description: String {
        guard let head = head else {
            return "Empty list"
        }
        return String(describing: head)
    }
}

extension LinkedList: Collection {
    /// A position in the list, which wraps a node (or `nil` for the end).
    public struct Index: Comparable {

        public var node: Node?

        static public func ==(lhs: Index, rhs: Index) -> Bool {
            lhs.node === rhs.node
        }

        static public func <(lhs: Index, rhs: Index) -> Bool {
            guard lhs != rhs else {
                return false
            }
            let nodes = sequence(first: lhs.node) { $0?.next }
            return nodes.contains { $0 === rhs.node }
        }
    }

    public var startIndex: Index {
        Index(node: head)
    }

    public var endIndex: Index {
        Index(node: tail?.next)
    }

    public func index(after i: Index) -> Index {
        Index(node: i.node?.next)
    }

    public subscript(position: Index) -> Value {
        position.node!.value
    }
}
