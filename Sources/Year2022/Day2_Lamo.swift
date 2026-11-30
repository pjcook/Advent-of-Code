/// Day 2 (alternative): Rock Paper Scissors via a lookup table.
///
/// There are only nine possible lines, so the score of each round can be precomputed for both
/// parts and simply summed. Credit: https://github.com/laposheureux/AdventOfCode22/blob/main/Day2.swift
public struct Day2Lamo {
    public init() {}

    /// Part 1 round scores, where the second column is the shape we play.
    private static let part1Scores: [String: Int] = [
        "A X": 4, "A Y": 8, "A Z": 3,
        "B X": 1, "B Y": 5, "B Z": 9,
        "C X": 7, "C Y": 2, "C Z": 6
    ]

    /// Part 2 round scores, where the second column is the outcome we need.
    private static let part2Scores: [String: Int] = [
        "A X": 3, "A Y": 4, "A Z": 8,
        "B X": 1, "B Y": 5, "B Z": 9,
        "C X": 2, "C Y": 6, "C Z": 7
    ]

    /// Part 1: the total score using the shape-based table.
    public func part1(_ input: [String]) -> Int {
        input.reduce(0) { $0 + Self.part1Scores[$1, default: 0] }
    }

    /// Part 2: the total score using the outcome-based table.
    public func part2(_ input: [String]) -> Int {
        input.reduce(0) { $0 + Self.part2Scores[$1, default: 0] }
    }
}
