import Foundation

/// An ordered pair of two values of the same type that can be used as a dictionary key or set member.
///
/// `Pair(1, 2)` and `Pair(2, 1)` are different; if order shouldn't matter, sort the values first.
///
/// ```swift
/// var seen = Set<Pair<String>>()
/// seen.insert(Pair("aq", "vc"))
/// seen.contains(Pair(a: "aq", b: "vc"))   // true
/// ```
public struct Pair<T: Hashable>: Hashable {
    public let a: T
    public let b: T

    public init(a: T, b: T) {
        self.a = a
        self.b = b
    }

    public init(_ a: T, _ b: T) {
        self.a = a
        self.b = b
    }
}
