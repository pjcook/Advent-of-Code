import Foundation

/// A node in a hand-built singly linked list.
///
/// Use this when you need direct control over the links (for example to splice nodes
/// in place). For a ready-made list type see ``LinkedList``.
///
/// ```swift
/// let first = LinkedNode(value: 1)
/// first.next = LinkedNode(value: 2)
/// first.next?.value   // 2
/// ```
public class LinkedNode<Value> {
    public let value: Value
    public var next: LinkedNode<Value>?
    public init(value: Value) {
        self.value = value
    }
}

/// A node in a hand-built doubly linked list, with links in both directions.
///
/// Linking both ways makes removal and insertion O(1) given a node, which suits repeatedly moving
/// items around a circle. Set both `next` and `previous` yourself when linking nodes.
public class DoubleLinkedNode<Value> {
    public let value: Value
    public var previous: DoubleLinkedNode<Value>?
    public var next: DoubleLinkedNode<Value>?
    public init(value: Value) {
        self.value = value
    }
}
