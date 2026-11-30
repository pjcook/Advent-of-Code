import Foundation

/// A circular sequence that hands out its values one at a time and wraps back to the start.
///
/// Useful for repeating a pattern forever, such as a left/straight/right sequence of turns.
///
/// ```swift
/// let turns = Ring(["left", "straight", "right"])
/// turns.next()   // "left"
/// turns.next()   // "straight"
/// turns.next()   // "right"
/// turns.next()   // "left"
/// ```
///
/// - Note: Two rings compare equal when they hold the same values, regardless of how far each
///   has advanced, but their hash values also include the current position.
public class Ring<Value: Hashable>: Hashable {
    public static func == (lhs: Ring<Value>, rhs: Ring<Value>) -> Bool {
        lhs.values == rhs.values
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(values)
        hasher.combine(index)
    }

    private var values: [Value]
    private var index = 0

    /// Creates a ring that starts at the first element of `values`.
    public init(_ values: [Value]) {
        self.values = values
    }

    /// Returns the current value and advances to the next, wrapping after the last.
    ///
    /// - Returns: The next value, or `nil` if the ring is empty.
    public func next() -> Value? {
        guard !values.isEmpty else { return nil }
        let value = values[index]
        index += 1
        if index >= values.count {
            index = 0
        }
        return value
    }
}
