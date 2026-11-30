import StandardLibraries

/// Day 11: Space Police.
///
/// An emergency hull-painting robot is driven by an Intcode program. The robot sits on a grid of
/// panels, each black (0) or white (1). The program reads the colour of the panel under the robot,
/// then outputs two values: the colour to paint it and whether to turn left (0) or right (1)
/// before moving forward one panel.
///
/// The `Computer` talks to this class through its delegate. `readInput` answers the "what colour
/// is the panel?" question, and `processOutput` alternates between receiving the colour to paint
/// and the turn instruction.
public final class Day11 {
    /// The robot's position and the way it is facing; it starts facing up.
    private var position = Point.zero
    private var direction = Direction.up
    /// The colour just output by the program, waiting for the turn that completes the pair.
    private var pendingColor: Int?
    private var finished = false
    /// Every panel the robot has painted (or the starting panel), with its colour.
    private var panels: [Point: Int] = [:]

    public init() {}

    /// Part 1: the number of panels painted at least once, starting on a black panel.
    ///
    /// Every panel the robot paints is recorded in `panels`, so the number of entries is the
    /// number of distinct panels painted. The starting panel is always painted first, so it is
    /// counted as well.
    public func part1(_ input: [Int]) -> Int {
        paint(input, startingColor: 0).count
    }

    /// Part 2: starts on a white panel and prints the registration identifier the robot paints.
    ///
    /// The painted white panels spell out a short code in capital letters; it is printed to the
    /// console to be read. The returned count of painted panels is only a convenience for tests.
    public func part2(_ input: [Int]) -> Int {
        let panels = paint(input, startingColor: 1)
        print(Self.registration(of: panels))
        return panels.count
    }

    /// Runs the robot until the program halts and returns the panels it painted.
    private func paint(_ program: [Int], startingColor: Int) -> [Point: Int] {
        let computer = Computer(forceWriteMode: false)
        computer.delegate = self
        computer.loadProgram(program)
        position = .zero
        direction = .up
        pendingColor = nil
        finished = false
        panels = [.zero: startingColor]

        while !finished {
            computer.tick()
        }

        return panels
    }

    /// Draws the white panels as a picture, one line per row.
    private static func registration(of panels: [Point: Int]) -> String {
        let xs = panels.keys.map(\.x)
        let ys = panels.keys.map(\.y)
        guard let minX = xs.min(), let maxX = xs.max(), let minY = ys.min(), let maxY = ys.max() else { return "" }

        return (minY...maxY).map { y in
            (minX...maxX).map { x in
                panels[Point(x: x, y: y), default: 0] == 1 ? "⚪️" : "⚫️"
            }.joined()
        }.joined(separator: "\n")
    }
}

extension Day11: ComputerDelegate {
    /// The program asks for the colour of the panel the robot is over; unpainted panels are black.
    public func readInput(id: Int) -> Int {
        panels[position, default: 0]
    }

    public func computerFinished(id: Int) {
        finished = true
    }

    /// Outputs arrive in pairs: first the colour to paint, then the direction to turn. After the
    /// turn the robot moves one panel forward.
    public func processOutput(id: Int, value: Int) {
        if let color = pendingColor {
            panels[position] = color
            direction = value == 0 ? direction.rotateLeft() : direction.rotateRight()
            position = position.moved(direction)
            pendingColor = nil
        } else {
            pendingColor = value
        }
    }
}
