import StandardLibraries

/// Day 4: Giant Squid.
///
/// A game of bingo is played on several 5x5 boards. Part 1 finds the first board to win and part
/// 2 the last, scoring each as the sum of its unmarked numbers multiplied by the number just called.
///
/// The game is simulated once: numbers are called in order, every board is marked, and each board
/// that completes a row or column is scored and removed. The scores are therefore in the order
/// the boards won, so part 1 wants the first and part 2 the last.
public struct Day4 {
    public init() {}

    public typealias Board = Grid<Int>
    public typealias NumberCalls = [Int]

    /// The value a marked cell is set to. Bingo numbers are never negative, so it is unambiguous.
    private static let marked = -1

    /// The width and height of every board.
    private static let size = 5

    /// Part 1: the score of the first board to win.
    public func part1(_ input: [String]) throws -> Int {
        try winningScores(input).first ?? -1
    }

    /// Part 2: the score of the last board to win, so the squid is certain to win.
    public func part2(_ input: [String]) throws -> Int {
        try winningScores(input).last ?? -1
    }

    /// Plays the whole game and returns the score of each board in the order they won.
    ///
    /// Boards that have won are dropped so they are not scored again. When several boards win on
    /// the same number they are scored in the order they appear in the input.
    private func winningScores(_ input: [String]) throws -> [Int] {
        let (numbers, allBoards) = try parse(input)
        var boards = allBoards
        var scores = [Int]()

        for number in numbers where !boards.isEmpty {
            boards = boards.compactMap { board in
                let board = callNumber(board, currentNumber: number)
                guard checkBoardForWin(board) else { return board }

                // Marked cells are set to -1, so the unmarked numbers are everything else.
                scores.append(board.items.filter { $0 != Self.marked }.reduce(0, +) * number)
                return nil
            }
        }

        return scores
    }

    /// Marks `currentNumber` on the board, if it is there, by overwriting it with `-1`.
    private func callNumber(_ board: Board, currentNumber: Int) -> Board {
        var board = board
        if let index = board.items.firstIndex(of: currentNumber) {
            board.items[index] = Self.marked
        }
        return board
    }

    /// A board has won when any complete row or column is marked (diagonals don't count).
    private func checkBoardForWin(_ board: Board) -> Bool {
        (0..<Self.size).contains { i in
            board.row(at: i).allSatisfy { $0 == Self.marked } || board.column(at: i).allSatisfy { $0 == Self.marked }
        }
    }

    /// Parses the input: a comma separated list of numbers, then blank-line separated 5x5 boards.
    ///
    /// Each board is flattened into a single array of 25 numbers, which is how `Grid` stores its
    /// cells. Splitting on spaces ignores the extra padding spaces before single-digit numbers.
    public func parse(_ input: [String]) throws -> (NumberCalls, [Board]) {
        guard let first = input.first else { throw RegularExpression.NoMatch(input: "") }
        let numberCalls = first.split(separator: ",").compactMap { Int($0) }

        let boards = input.dropFirst().split(separator: "").map { rows in
            let items = rows.joined(separator: " ").split(separator: " ").compactMap { Int($0) }
            return Board(columns: Self.size, items: items)
        }

        return (numberCalls, boards)
    }
}
