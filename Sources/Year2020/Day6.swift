/// Day 6: Custom Customs.
///
/// Passengers answer yes/no questions `a`-`z`; each line is one passenger's "yes" answers and
/// blank lines separate groups. Part 1 sums, per group, the number of questions *anyone* answered
/// yes to (set union). Part 2 sums the questions *everyone* in the group answered yes to
/// (set intersection).
///
/// ``count(input:reduce:)`` splits the input into groups and sums a per-group score, so each
/// implementation below only needs to say how to score a single group. Several variants are kept
/// to compare their speed.
public struct Day6 {
    public init() {}

    /// Splits `input` into groups on blank lines and sums `reduce` over every group.
    public static func count(input: [String], reduce: (_ input: ArraySlice<String>) -> Int) -> Int {
        input
            .split(whereSeparator: \.isEmpty)
            .map(reduce)
            .reduce(0, +)
    }

    /// Part 1 score: the number of distinct answers in the group (union of the members' sets).
    public static func reduce_part1(_ input: ArraySlice<String>) -> Int {
        var responses = Set<UnicodeScalar>()
        input.forEach { responses.formUnion($0.unicodeScalars) }
        return responses.count
    }

    /// Part 1 score, joining all the group's answers into one string and de-duplicating it.
    public static func reduce_part1_v2(_ input: ArraySlice<String>) -> Int {
        Set(input.joined()).count
    }

    /// Part 1 score, built with `reduce(into:)`.
    public static func reduce_part1_v3(_ input: ArraySlice<String>) -> Int {
        input.reduce(into: Set<UnicodeScalar>()) { $0.formUnion($1.unicodeScalars) }.count
    }

    /// Part 2 score: the number of answers given by every member of the group.
    ///
    /// Each member's answers are distinct, so an answer given by everyone is counted exactly
    /// `input.count` times across the group.
    public static func reduce_part2(_ input: ArraySlice<String>) -> Int {
        let groupMemberCount = input.count
        var responses = [UnicodeScalar: Int]()
        for member in input {
            for answer in member.unicodeScalars {
                responses[answer, default: 0] += 1
            }
        }
        return responses.values.count { $0 == groupMemberCount }
    }

    /// Part 2 score, counting over the group's answers joined into a single string.
    public static func reduce_part2_v2(_ input: ArraySlice<String>) -> Int {
        let groupMemberCount = input.count
        var responses = [UnicodeScalar: Int]()
        for answer in input.joined().unicodeScalars {
            responses[answer, default: 0] += 1
        }
        return responses.values.count { $0 == groupMemberCount }
    }

    /// Part 1 answer computed directly, with one set per group.
    public static func part1_daniel(input: [String]) -> Int {
        input
            .split(separator: "")
            .map { Set($0.joined()).count }
            .reduce(0, +)
    }

    /// Part 2 answer computed directly: intersect the members' answer sets within each group.
    public static func part2_daniel(input: [String]) -> Int {
        input
            .split(separator: "")
            .compactMap { group in
                group.first.map { head in
                    group.dropFirst().reduce(Set(head)) { $0.intersection($1) }.count
                }
            }
            .reduce(0, +)
    }
}
