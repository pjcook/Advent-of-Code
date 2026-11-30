import StandardLibraries

/// Day 17: No Such Thing as Too Much.
///
/// Eggnog must be stored in containers of various sizes, filling each used container completely.
/// Part 1 counts the combinations of containers that hold exactly 150 litres; part 2 counts only
/// those using the fewest containers.
public struct Day17 {
    public init() {}

    /// Part 1: how many different combinations of containers hold exactly `litres`?
    ///
    /// Containers of equal size are still different containers, so each is counted separately.
    public func part1(_ input: [Int], litres: Int = 150) -> Int {
        waysToFill(litres, using: input).reduce(0, +)
    }

    /// Part 2: how many ways are there to hold exactly `litres` using the *minimum* number of containers?
    public func part2(_ input: [Int], litres: Int = 150) -> Int {
        waysToFill(litres, using: input).first { $0 > 0 } ?? 0
    }

    /// `result[n]` is the number of combinations of exactly `n` containers that hold `litres`.
    ///
    /// This is a dynamic-programming knapsack count. `ways[n][v]` is the number of ways to reach a
    /// volume of `v` litres using `n` containers from those considered so far. Each container is
    /// considered once; for every existing way, it can be added to give a combination with one
    /// more container and `size` more litres. Looping `n` and `v` downwards makes sure a container
    /// is never used twice in the same combination.
    private func waysToFill(_ litres: Int, using containers: [Int]) -> [Int] {
        var ways = [[Int]](repeating: [Int](repeating: 0, count: litres + 1), count: containers.count + 1)
        ways[0][0] = 1

        for size in containers where size <= litres {
            for used in stride(from: containers.count - 1, through: 0, by: -1) {
                for volume in stride(from: litres - size, through: 0, by: -1) where ways[used][volume] > 0 {
                    ways[used + 1][volume + size] += ways[used][volume]
                }
            }
        }

        return ways.map { $0[litres] }
    }
}
