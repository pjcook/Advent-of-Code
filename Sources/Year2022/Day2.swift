/// Day 2: Rock Paper Scissors.
///
/// Each line of the strategy guide holds the opponent's move (`A`, `B`, `C`) and a second column
/// (`X`, `Y`, `Z`). Part 1 reads the second column as our own move, part 2 as the desired
/// outcome (lose, draw, win). Either way the round score is the shape we play (1-3) plus the
/// outcome (0, 3 or 6), so both parts reduce to working out the missing half of that pair.
public struct Day2 {
    public init() {}

    /// A hand shape, whose raw value is the points it scores.
    enum RockPaperScissors: Int {
        case rock = 1
        case paper = 2
        case scissors = 3

        /// Reads `A`/`B`/`C` (opponent) or `X`/`Y`/`Z` (part 1 reading of our column).
        init?(rawValue: Character) {
            switch rawValue {
            case "A", "X": self = .rock
            case "B", "Y": self = .paper
            case "C", "Z": self = .scissors
            default: return nil
            }
        }

        /// Part 1 round score when the opponent plays `self` and we play `other`.
        func scoreForPart1(_ other: RockPaperScissors) -> Int {
            other.rawValue + GameResult(self, other).rawValue
        }

        /// Part 2 round score when the opponent plays `self` and we need `expectedResult`.
        func scoreForPart2(_ expectedResult: GameResult) -> Int {
            requiredForExpectation(expectedResult).rawValue + expectedResult.rawValue
        }

        /// The shape we must play against `self` to achieve `expectedResult`.
        func requiredForExpectation(_ expectedResult: GameResult) -> RockPaperScissors {
            switch (self, expectedResult) {
            case (.rock, .lose), (.paper, .win), (.scissors, .draw): .scissors
            case (.rock, .draw), (.paper, .lose), (.scissors, .win): .rock
            case (.rock, .win), (.paper, .draw), (.scissors, .lose): .paper
            }
        }
    }

    /// The outcome of a round for us, whose raw value is the points it scores.
    enum GameResult: Int {
        case lose = 0
        case draw = 3
        case win = 6

        /// Reads the part 2 reading of the second column: `X` lose, `Y` draw, `Z` win.
        init?(rawValue: Character) {
            switch rawValue {
            case "X": self = .lose
            case "Y": self = .draw
            case "Z": self = .win
            default: return nil
            }
        }

        /// The result for us when the opponent plays `opponent` and we play `ours`.
        init(_ opponent: RockPaperScissors, _ ours: RockPaperScissors) {
            switch (opponent, ours) {
            case (.rock, .rock), (.paper, .paper), (.scissors, .scissors): self = .draw
            case (.rock, .paper), (.paper, .scissors), (.scissors, .rock): self = .win
            case (.rock, .scissors), (.paper, .rock), (.scissors, .paper): self = .lose
            }
        }
    }

    /// Part 1: the total score if the second column is the shape we play.
    public func part1(_ input: [String]) -> Int {
        total(input) { opponent, column in
            RockPaperScissors(rawValue: column).map(opponent.scoreForPart1)
        }
    }

    /// Part 2: the total score if the second column is the outcome we need.
    public func part2(_ input: [String]) -> Int {
        total(input) { opponent, column in
            GameResult(rawValue: column).map(opponent.scoreForPart2)
        }
    }

    /// Sums the score of every round, using `score` to interpret the second column.
    /// Blank or malformed lines score nothing.
    private func total(_ input: [String], score: (RockPaperScissors, Character) -> Int?) -> Int {
        input.reduce(0) { total, line in
            guard let first = line.first, let last = line.last,
                  let opponent = RockPaperScissors(rawValue: first) else { return total }
            return total + (score(opponent, last) ?? 0)
        }
    }
}
