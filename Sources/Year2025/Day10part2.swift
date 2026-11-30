import Algorithms

/// Day 10, part 2: reach the joltage levels.
///
/// Now each button press adds one to every counter it is wired to, and every counter must end up
/// at an exact target. Searching over press counts directly is hopeless, so this uses the
/// "bifurcation" idea from
/// https://www.reddit.com/r/adventofcode/comments/1pk87hl/2025_day_10_part_2_bifurcate_your_way_to_victory/
///
/// Split the presses of each button into an odd or even count. The buttons pressed an odd number
/// of times, each once, fix the parity of every counter. What is left is an even number of presses
/// of each button, which is the same as pressing a set of buttons `n` times and doubling the
/// result. So to solve a goal:
///
/// 1. choose a subset of buttons to press once each, whose total effect has the same parity as
///    the goal and does not exceed it;
/// 2. subtract that effect, halve what remains, and solve that smaller goal recursively;
/// 3. the cost is the subset size plus twice the cost of the smaller goal.
///
/// The cheapest choice wins. Goals shrink by half each level so the recursion is shallow, and the
/// same goals recur a lot so the results are memoised.
public struct Day10part2 {
    public init() {}

    /// A stand-in for "no way to reach this goal", large enough never to win a comparison.
    private static let unreachable = 1_000_000

    /// The fewest presses needed to reach the joltage of every machine, added up.
    public func solve(_ input: [String]) -> Int {
        input
            .compactMap(Day10.Machine.init)
            .reduce(0) { $0 + fewestPresses(for: $1) }
    }

    /// The fewest presses that bring one machine's counters to its joltage levels.
    private func fewestPresses(for machine: Day10.Machine) -> Int {
        var solver = Solver(patterns: patterns(for: machine))
        return solver.cost(of: machine.joltage)
    }

    /// Every effect that pressing each button at most once can have, with the fewest buttons
    /// that produce it, grouped by the parity of the effect on each counter.
    ///
    /// Subsets are tried smallest first, so the first time an effect appears is its cheapest.
    private func patterns(for machine: Day10.Machine) -> [[Int]: [[Int]: Int]] {
        let counterCount = machine.joltage.count
        var result: [[Int]: [[Int]: Int]] = [:]

        for size in 0...machine.buttons.count {
            for subset in machine.buttons.indices.combinations(ofCount: size) {
                var effect = Array(repeating: 0, count: counterCount)
                for button in subset {
                    for counter in machine.buttons[button] where counter < counterCount {
                        effect[counter] += 1
                    }
                }

                let parity = effect.map { $0 % 2 }
                if result[parity, default: [:]][effect] == nil {
                    result[parity, default: [:]][effect] = size
                }
            }
        }

        return result
    }

    /// Memoised recursive search over goals.
    private struct Solver {
        let patterns: [[Int]: [[Int]: Int]]
        var cache: [[Int]: Int] = [:]

        init(patterns: [[Int]: [[Int]: Int]]) {
            self.patterns = patterns
        }

        /// The fewest presses to reach `goal`, or `unreachable` if none exist.
        mutating func cost(of goal: [Int]) -> Int {
            if goal.allSatisfy({ $0 == 0 }) { return 0 }
            if let cached = cache[goal] { return cached }

            var best = Day10part2.unreachable
            let parity = goal.map { $0 % 2 }

            for (effect, presses) in patterns[parity] ?? [:] where zip(effect, goal).allSatisfy({ $0 <= $1 }) {
                let remainder = zip(effect, goal).map { ($1 - $0) / 2 }
                best = min(best, presses + 2 * cost(of: remainder))
            }

            cache[goal] = best
            return best
        }
    }
}
