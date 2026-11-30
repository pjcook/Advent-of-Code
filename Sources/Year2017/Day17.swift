/// Day 17: Spinlock.
///
/// A circular buffer starts as just `[0]`. For each new value the spinlock steps forward by the
/// puzzle input, then inserts the value straight after that position and moves onto it.
public struct Day17 {
    public init() {}

    /// Part 1: the value just after 2017 once 2017 values have been inserted.
    public func part1(_ input: Int) -> Int {
        var buffer = [0]
        var position = 0

        for value in 1...2017 {
            position = (position + input) % buffer.count + 1
            buffer.insert(value, at: position)
        }

        return buffer[(position + 1) % buffer.count]
    }

    /// Part 2: the value just after 0 once 50 million values have been inserted.
    ///
    /// Building a buffer of 50 million entries is unnecessary. Every insertion lands after
    /// position 0, so 0 always stays at the front, and the value after it is whatever was last
    /// inserted at position 1. Only the position needs tracking, and the buffer holds `value`
    /// entries just before `value` is inserted.
    public func part2(_ input: Int) -> Int {
        var position = 0
        var valueAfterZero = 0

        for value in 1...50_000_000 {
            position = (position + input) % value + 1
            if position == 1 {
                valueAfterZero = value
            }
        }

        return valueAfterZero
    }
}
