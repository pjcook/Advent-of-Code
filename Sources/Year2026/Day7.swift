import StandardLibraries

/// Day 7 of Advent of Code 2026: Lava Flows.
///
/// The input is a list of named 2D locations. Each line is one of:
///
/// - `X is at 123,456`: the location is at fixed coordinates.
/// - `Y is -2,+8 from X`: `Y` is offset from `X` by the given amount.
/// - `Z is between X and Y`: `Z` is exactly halfway between `X` and `Y`.
///
/// Every line is a linear equation, once per axis, so the whole input is a system of equations.
/// Lines can be used in either direction (knowing `Y` and the offset gives `X`) and a location
/// can be described by several lines, so simply following definitions is not enough. Instead the
/// equations are combined by elimination until the requested location is the only unknown left
/// (see ``LinearEquationSolver``).
public struct Day7 {
    public init() {}

    /// Part 1: the coordinates of the `SHOVEL`.
    public func part1(_ input: [String]) -> Point {
        solve(for: "SHOVEL", in: input)
    }

    /// Part 2: the coordinates of the `X` marking where the barrel is buried.
    public func part2(_ input: [String]) -> Point {
        solve(for: "X", in: input)
    }
}

extension Day7 {
    /// Finds the coordinates of the location named `id`.
    ///
    /// The x and y axes never interact, so each gets its own solver.
    private func solve(for id: String, in input: [String]) -> Point {
        var solverX = EquationSolver()
        var solverY = EquationSolver()

        for instruction in input.compactMap(Instruction.init) {
            let equations = instruction.equations
            solverX.add(equations.x)
            solverY.add(equations.y)
        }

        guard let x = solverX.value(of: id), let y = solverY.value(of: id) else {
            fatalError("Could not resolve \(id)")
        }

        return Point(x, y)
    }
}

// MARK: - Instructions

extension Day7 {
    /// What a single line of input says about a location.
    enum Command: Equatable {
        /// The location is at a fixed point.
        case at(Point)
        /// The location is offset by the point from another location.
        case from(Point, String)
        /// The location is halfway between two other locations.
        case between(String, String)
    }

    /// One parsed line of input, describing the location named `id`.
    struct Instruction: Equatable {
        let id: String
        let command: Command

        init?(_ input: String) {
            let parts = input.split(separator: " ").map(String.init)
            guard parts.count >= 4 else { return nil }

            id = parts[0]
            switch parts[2] {
                case "at":
                    guard let point = Instruction.point(parts[3]) else { return nil }
                    command = .at(point)

                case "between":
                    guard parts.count >= 6 else { return nil }
                    command = .between(parts[3], parts[5])

                default:
                    guard parts.count >= 5, let point = Instruction.point(parts[2]) else { return nil }
                    command = .from(point, parts[4])
            }
        }

        /// Parses coordinates such as `10606,13707` or `+17,-161`.
        private static func point(_ text: String) -> Point? {
            let values = text.split(separator: ",").compactMap { Int($0) }
            guard values.count == 2 else { return nil }
            return Point(values[0], values[1])
        }

        /// This instruction as an equation for each axis.
        ///
        /// - `Y is at p` gives `Y = p`.
        /// - `Y is d from X` gives `Y - X = d`.
        /// - `Z is between A and B` gives `Z = (A + B) / 2`, which is stored as `2Z - A - B = 0`
        ///   so that every coefficient stays a whole number.
        var equations: (x: Equation, y: Equation) {
            switch command {
                case let .at(point):
                    (
                        Equation([id: 1], total: point.x),
                        Equation([id: 1], total: point.y)
                    )
                case let .from(point, other):
                    (
                        Equation([id: 1, other: -1], total: point.x),
                        Equation([id: 1, other: -1], total: point.y)
                    )
                case let .between(a, b):
                    (
                        Equation([id: 2, a: -1, b: -1], total: 0),
                        Equation([id: 2, a: -1, b: -1], total: 0)
                    )
            }
        }
    }
}

// MARK: - Equations

extension Day7 {
    /// Equations over named locations, solved with ``LinearEquationSolver``.
    typealias Equation = LinearEquation<String>
    typealias EquationSolver = LinearEquationSolver<String>
}
