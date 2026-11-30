import StandardLibraries

/// Day 13: Care Package.
///
/// An arcade cabinet runs an Intcode program that draws a breakout game. The program outputs
/// triples `x, y, tile`: the tile to draw at that position. The special position `-1, 0` gives
/// the current score instead. In part 2 the program is patched to play for free, and the joystick
/// (input) controls the paddle.
public final class Day13 {
    private var finished = false
    /// Output values received so far for the triple being built.
    private var pending: [Int] = []
    private var tiles = [Point: BlockTile]()
    private var score = 0
    private var paddleX = 0
    private var ballX = 0

    public init() {}

    /// Part 1: the number of block tiles on screen when the game exits.
    ///
    /// The program only draws; it is never asked for joystick input, so the final contents of the
    /// screen are simply replayed from the output, and the blocks counted.
    public func part1(_ input: [Int]) -> Int {
        play(input)
        return tiles.values.count { $0 == .block }
    }

    /// Part 2: the score after the last block has been broken.
    ///
    /// The paddle plays itself: every time the game asks for joystick input, the paddle moves
    /// towards the ball's column, which is always enough to keep the ball in play. The score is
    /// updated by the special `-1, 0` output; after the program halts, it holds the final score.
    public func part2(_ input: [Int]) -> Int {
        play(input)
        return score
    }

    /// Runs the game to the end, tracking the screen, score and the paddle and ball positions.
    private func play(_ program: [Int]) {
        let computer = Computer(forceWriteMode: false)
        computer.delegate = self
        computer.loadProgram(program)
        finished = false
        pending = []
        tiles = [:]
        score = 0
        paddleX = 0
        ballX = 0

        while !finished {
            computer.tick()
        }
    }
}

extension Day13: ComputerDelegate {
    /// The joystick: tilt towards the ball (-1 left, 1 right) or stay neutral when beneath it.
    public func readInput(id: Int) -> Int {
        (ballX - paddleX).signum()
    }

    public func computerFinished(id: Int) {
        finished = true
    }

    /// Collects output values into `x, y, tile` triples and updates the screen.
    public func processOutput(id: Int, value: Int) {
        pending.append(value)
        guard pending.count == 3 else { return }

        let point = Point(x: pending[0], y: pending[1])
        let value = pending[2]
        pending = []

        if point == Point(x: -1, y: 0) {
            score = value
        } else if let tile = BlockTile(rawValue: value) {
            tiles[point] = tile
            if tile == .horizontalPaddle { paddleX = point.x }
            if tile == .ball { ballX = point.x }
        }
    }
}

/// What can be drawn in a cell of the arcade screen.
public enum BlockTile: Int {
    case empty = 0
    case wall = 1
    case block = 2
    case horizontalPaddle = 3
    case ball = 4
}
