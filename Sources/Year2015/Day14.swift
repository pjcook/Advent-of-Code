import StandardLibraries

/// Day 14: Reindeer Olympics.
///
/// Reindeer fly at a fixed speed for a set time, then must rest for a set time, repeating until
/// the race ends. Part 1 asks who has travelled furthest at the end; part 2 awards a point each
/// second to whoever is leading.
public struct Day14 {
    public init() {}

    private static let regex = try! RegularExpression(
        pattern: #"^(\w+) can fly (\d+) km/s for (\d+) seconds, but then must rest for (\d+) seconds\.$"#
    )

    /// A reindeer's name and flying/resting pattern.
    public struct Reindeer {
        public let name: String
        /// Distance covered per second while flying.
        public let speed: Int
        /// How many seconds it flies before resting.
        public let time: Int
        /// How many seconds it rests before flying again.
        public let rest: Int

        /// Parses a line such as `Comet can fly 14 km/s for 10 seconds, but then must rest for 127 seconds.`.
        public init(_ input: String) throws {
            let match = try Day14.regex.match(input)
            name = try match.string(at: 0)
            speed = try match.integer(at: 1)
            time = try match.integer(at: 2)
            rest = try match.integer(at: 3)
        }

        /// How far the reindeer has travelled after `seconds`.
        ///
        /// A fly-then-rest pair is one cycle. Whole cycles each cover `time * speed`, and the
        /// leftover seconds are spent flying for at most `time` of them.
        public func distance(in seconds: Int) -> Int {
            let cycle = time + rest
            let (wholeCycles, remainder) = seconds.quotientAndRemainder(dividingBy: cycle)
            return (wholeCycles * time + min(remainder, time)) * speed
        }
    }

    /// Part 1: the distance travelled by the winning reindeer after `totalTime` seconds.
    public func part1(_ input: [String], totalTime: Int) throws -> Int {
        try parse(input).map { $0.distance(in: totalTime) }.max() ?? 0
    }

    /// Part 2: the most points any reindeer has after `totalTime` seconds.
    ///
    /// At the end of every second each reindeer currently in the lead (ties included) gets a point.
    public func part2(_ input: [String], totalTime: Int) throws -> Int {
        let reindeer = try parse(input)
        var scores = [String: Int]()

        for second in 1...totalTime {
            let distances = reindeer.map { ($0.name, $0.distance(in: second)) }
            let lead = distances.map(\.1).max() ?? 0
            for (name, distance) in distances where distance == lead {
                scores[name, default: 0] += 1
            }
        }

        return scores.values.max() ?? -1
    }

    public func parse(_ input: [String]) throws -> [Reindeer] {
        try input.map(Reindeer.init)
    }
}
