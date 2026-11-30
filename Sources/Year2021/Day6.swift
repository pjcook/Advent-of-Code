/// Day 6: Lanternfish.
///
/// Each lanternfish has a timer counting down the days until it spawns a new fish. A fish that
/// has just spawned resets to 6, and the new fish starts at 8. The answer is how many fish exist
/// after a number of days.
public struct Day6 {
    public init() {}

    /// Part 1 (brute force): simulates every fish individually.
    ///
    /// This works for 80 days but the population doubles roughly every 7 days, so it is far too
    /// slow and large for 256 days; `part2` handles both.
    public func part1(_ input: [Int], days: Int) -> Int {
        var fishes = input
        for _ in 0..<days {
            // Fish appended during the day are not visited until tomorrow because `enumerated`
            // iterates over a copy of the array.
            for (index, fish) in fishes.enumerated() {
                if fish == 0 {
                    fishes[index] = 6
                    fishes.append(8)
                } else {
                    fishes[index] = fish - 1
                }
            }
        }
        return fishes.count
    }

    /// Part 2: counts how many fish have each timer value instead of tracking each fish.
    ///
    /// Timers run from 0 to 8, so nine counters are enough. Each day every counter moves one place
    /// towards zero: the fish with timer 0 (`value`) reset to 6, joining those that were at 7, and
    /// the same number of newborns appear at 8.
    public func part2(_ input: [Int], days: Int) -> Int {
        var fishes = Array(repeating: 0, count: 9)
        for timer in input {
            fishes[timer] += 1
        }

        for _ in 0..<days {
            let spawning = fishes.removeFirst()
            fishes[6] += spawning
            fishes.append(spawning)
        }
        return fishes.reduce(0, +)
    }
}
