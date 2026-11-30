import StandardLibraries

/// Day 19: An Elephant Named Joseph.
///
/// Elves sit in a circle, each taking the presents of another elf and removing them from the game,
/// until one elf holds everything. This is the Josephus problem. Elves are simulated with queues
/// so every removal and turn change costs constant time, giving a linear-time solution even for
/// millions of elves.
public struct Day19 {
    public init() {}

    /// Part 1: each elf steals from the elf to their left.
    ///
    /// The thief goes to the back of the queue after stealing and the victim, who was next in line,
    /// is dropped. That is the same as dequeuing two elves and re-queuing the first.
    public func part1(_ input: Int) -> Int {
        var elves = Queue<Int>()
        for elf in 1...input { elves.enqueue(elf) }

        while elves.count > 1 {
            guard let thief = elves.dequeue() else { break }
            _ = elves.dequeue()
            elves.enqueue(thief)
        }

        return elves.first ?? -1
    }

    /// Part 2: each elf steals from the elf directly across the circle.
    ///
    /// The circle is split into two halves so the elf across is always the front of the second
    /// half: `current` elves wait in `front` (the current elf first), their opposites in `back`.
    /// Each turn the opposite elf is dropped, the current elf moves to the end of the circle (the
    /// back of `back`), and elves are shifted from `back` to `front` to keep the halves balanced,
    /// so that the opposite elf stays at the front of `back`.
    public func part2(_ input: Int) -> Int {
        var front = Queue<Int>()
        var back = Queue<Int>()
        for elf in 1...input {
            if elf <= input / 2 { front.enqueue(elf) } else { back.enqueue(elf) }
        }

        while front.count + back.count > 1 {
            _ = back.dequeue()
            if let current = front.dequeue() { back.enqueue(current) }

            while front.count < (front.count + back.count) / 2, let elf = back.dequeue() {
                front.enqueue(elf)
            }
        }

        return front.first ?? back.first ?? -1
    }
}
