import StandardLibraries

/// Day 13: Claw Contraption.
///
/// Each machine has two buttons that move the claw by a fixed (x, y) step, and a prize position.
/// Button A costs 3 tokens per press and button B costs 1. We find the cheapest way to land
/// exactly on the prize, and total the cost over every winnable machine. In part 2 the prize is
/// 10,000,000,000,000 further away in both axes.
///
/// Reaching the prize needs `a * ax + b * bx = px` and `a * ay + b * by = py`, two linear
/// equations in two unknowns. Unless the buttons are parallel there is at most one solution, found
/// directly with Cramer's rule and valid only if both press counts are non-negative whole
/// numbers. Searching press counts would be hopeless for part 2.
public struct Day13 {
    public init() {}

    /// How far the prize is moved in part 2, in each axis.
    private static let prizeOffset = 10_000_000_000_000

    /// Part 1: the fewest tokens needed to win every winnable prize.
    public func part1(_ input: [String]) -> Int {
        totalCost(input, adjusted: false)
    }

    /// Part 2: as part 1, with the prizes much further away.
    public func part2(_ input: [String]) -> Int {
        totalCost(input, adjusted: true)
    }

    /// Part 2 under its alternative name, kept for the tests that call it.
    public func part2b(_ input: [String]) -> Int {
        part2(input)
    }

    /// A claw machine: the two button steps and the prize position.
    struct Game: Hashable {
        let a: Point
        let b: Point
        let prize: Point
    }

    private static let buttonRegex = try! RegularExpression(pattern: #"^Button [AB]: X\+(\d+), Y\+(\d+)$"#)
    private static let prizeRegex = try! RegularExpression(pattern: #"^Prize: X=(\d+), Y=(\d+)$"#)

    private func totalCost(_ input: [String], adjusted: Bool) -> Int {
        parse(input).reduce(0) { $0 + solve($1, adjusted: adjusted) }
    }
}

extension Day13 {
    /// Reads machines described by three lines (button A, button B, prize) separated by blank lines.
    func parse(_ input: [String]) -> [Game] {
        let lines = input.filter { !$0.isEmpty }
        var games = [Game]()

        for start in stride(from: 0, to: lines.count - 2, by: 3) {
            guard let a = try? point(of: Self.buttonRegex, in: lines[start]),
                  let b = try? point(of: Self.buttonRegex, in: lines[start + 1]),
                  let prize = try? point(of: Self.prizeRegex, in: lines[start + 2]) else { continue }

            games.append(Game(a: a, b: b, prize: prize))
        }

        return games
    }

    /// The two numbers captured by `regex` in `line`, as a point.
    private func point(of regex: RegularExpression, in line: String) throws -> Point {
        let match = try regex.match(line)
        return Point(try match.integer(at: 0), try match.integer(at: 1))
    }

    /// The cheapest cost of winning the game, or 0 if it cannot be won.
    ///
    /// Cramer's rule gives `a = (px*by - py*bx) / det` and `b = (ax*py - ay*px) / det` where
    /// `det = ax*by - ay*bx`. Both must divide exactly and be non-negative.
    func solve(_ game: Game, adjusted: Bool) -> Int {
        let offset = adjusted ? Self.prizeOffset : 0
        let px = game.prize.x + offset
        let py = game.prize.y + offset
        let determinant = game.a.x * game.b.y - game.a.y * game.b.x
        guard determinant != 0 else { return solveParallel(game, adjusted: adjusted) }

        let aNumerator = px * game.b.y - py * game.b.x
        let bNumerator = game.a.x * py - game.a.y * px
        guard aNumerator % determinant == 0, bNumerator % determinant == 0 else { return 0 }

        let a = aNumerator / determinant
        let b = bNumerator / determinant
        guard a >= 0, b >= 0 else { return 0 }
        return a * 3 + b
    }

    /// Handles buttons that move in the same direction, where the equations have many solutions
    /// (or none) rather than exactly one.
    ///
    /// Button B is tried first with the most presses, since it is the cheaper button, and the
    /// first combination that reaches the prize is the cheapest.
    func solveParallel(_ game: Game, adjusted: Bool) -> Int {
        let offset = adjusted ? Self.prizeOffset : 0
        let valueX = game.prize.x + offset
        let valueY = game.prize.y + offset
        guard game.a.x > 0, game.b.x > 0 else { return 0 }

        for bPresses in (0...valueX / game.b.x).reversed() {
            let remainingX = valueX - game.b.x * bPresses
            guard remainingX % game.a.x == 0 else { continue }

            let aPresses = remainingX / game.a.x
            if game.b.y * bPresses + game.a.y * aPresses == valueY {
                return aPresses * 3 + bPresses
            }
        }

        return 0
    }
}
