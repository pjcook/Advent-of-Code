import StandardLibraries

/// Day 7 of Advent of Code 2026.
///
/// Awaiting a solution: this is a placeholder template and both parts currently return `0`.
public struct Day7 {
    public init() {}

    /// Part 1: not yet solved.
    public func part1(_ input: [String]) -> Point {
        let instructions = parse(input)
        let shovel = instructions["SHOVEL"]!.first!
        return solve(from: shovel, with: parse(input))
    }

    public func part1b(_ input: [String]) -> Point {
        let map = Map(instructions: parse(input))
        return map.solve(for: "SHOVEL")
    }

    /// Part 2: not yet solved.
    public func part2(_ input: [String]) -> Point {
        let map = Map(instructions: parse(input))
        return map.solve(for: "X")
    }
}

extension Day7 {
    func solve(from: Instruction, with instructions: [String: [Instruction]]) -> Point {
        switch from.command {
            case let .at(point):
                return point
            case let .from(point, a):
                return solve(from: instructions[a]!.first!, with: instructions) + point
            case let .between(a, b):
                let pointB = solve(from: instructions[b]!.first!, with: instructions)
                let pointA = solve(from: instructions[a]!.first!, with: instructions)
                let diff = pointB - pointA
                return pointB - Point(diff.x / 2, diff.y / 2)
        }
    }
}

extension Day7 {
    final class Map {
        private let instructions: [Instruction]

        init(instructions: [String : [Instruction]]) {
            var flattened = [Instruction]()
            for options in instructions.values {
                for option in options {
                    flattened.append(option)
                }
            }
            self.instructions = flattened
        }

        func solve(for id: String) -> Point {
            var solverX = EquationSolver()
            var solverY = EquationSolver()

            for instruction in instructions {
                let (ex, ey) = equations(for: instruction)
                solverX.add(ex)
                solverY.add(ey)
            }

            guard let x = solverX.value(of: id), let y = solverY.value(of: id) else {
                fatalError("Could not resolve \(id)")
            }

            return Point(x,y)
        }

        func equations(for instruction: Instruction) -> (x: Equation, y: Equation) {
            switch instruction.command {
                case let .at(point):
                    (
                        Equation(coefficients: [instruction.id: 1], total: point.x),
                        Equation(coefficients: [instruction.id: 1], total: point.y),
                        )
                case let .from(point, a):
                    (
                        Equation(coefficients: [instruction.id: 1, a: -1], total: point.x),
                        Equation(coefficients: [instruction.id: 1, a: -1], total: point.y),
                    )
                case let .between(a, b):
                    (
                        Equation(coefficients: [instruction.id: 2, a: -1, b: -1], total: 0),
                        Equation(coefficients: [instruction.id: 2, a: -1, b: -1], total: 0),
                    )
            }
        }
    }

    struct EquationSolver {
        private var pivots: [String: Equation] = [:]

        mutating func add(_ equation: Equation) {
            var reduced = reduce(equation)
            reduced.normalise()
            guard let variable = reduced.coefficients.keys.min() else {
                // nothing left: the equation told us nothing new (total should be 0)
                return
            }
            pivots[variable] = reduced
        }

        /// Combines two equations so that `variable` cancels out.
        func eliminate(_ variable: String, from equation: Equation, using pivot: Equation) -> Equation {
            let a = equation.coefficients[variable, default: 0]
            let b = pivot.coefficients[variable, default: 0]
            var result = Equation(coefficients: [:], total: equation.total * b - pivot.total * a)
            for (k, v) in equation.coefficients {
                result.coefficients[k, default: 0] += v * b
            }
            for (k, v) in pivot.coefficients {
                result.coefficients[k, default: 0] -= v * a
            }
            result.normalise()
            return result
        }

        private func reduce(_ equation: Equation, excluding skip: String? = nil) -> Equation {
            var result = equation
            while let variable = result.coefficients.keys.first(where: { $0 != skip && pivots[$0] != nil }) {
                result = eliminate(variable, from: result, using: pivots[variable]!)
            }
            return result
        }

        func value(of id: String) -> Int? {
            guard let pivot = pivots[id] else { return nil }
            let reduced = reduce(pivot, excluding: id)
            guard reduced.coefficients.count == 1,
                  let coefficient = reduced.coefficients[id],
                  reduced.total % coefficient == 0 else { return nil }
            return reduced.total / coefficient
        }
    }

    struct Equation {
        var coefficients: [String: Int]
        var total: Int

        mutating func normalise() {
            coefficients = coefficients.filter { $0.value != 0 }
            let divisor = coefficients.values.reduce(abs(total)) {
                greatestCommonDivisor($0, $1)
            }
            if divisor > 1 {
                for key in coefficients.keys { coefficients[key]? /= divisor }
                total /= divisor
            }
        }
    }

    enum Command: Equatable {
        case at(Point)
        case from(Point, String)
        case between(String, String)
    }

    final class Instruction: Equatable {
        static func == (lhs: borrowing Day7.Instruction, rhs: borrowing Day7.Instruction) -> Bool {
            lhs.id == rhs.id && lhs.command == rhs.command
        }
        
        let id: String
        var command: Command

        init(id: String, command: Command) {
            self.id = id
            self.command = command
        }

        init?(_ input: String) {
            let parts = input.components(separatedBy: " ")
            self.id = String(parts[0])
            switch parts[2] {
                case "at":
                    let parts2 = parts.last!.components(separatedBy: ",").map {
                        Int(String($0))!
                    }
                    self.command = .at(Point(parts2.first!, parts2.last!))

                case "between":
                    self.command = .between(parts[3], parts[5])

                default:
                    let parts2 = parts[2].components(separatedBy: ",").map {
                        Int(String($0))!
                    }
                    self.command = .from(Point(parts2.first!, parts2.last!), parts.last!)
            }
        }
    }

    func parse(_ input: [String]) -> [String: [Instruction]] {
        input
            .compactMap(Instruction.init)
            .reduce(into: [String: [Instruction]]()) {
                var instructions = $0[$1.id, default: []]
                instructions.append($1)
                $0[$1.id] = instructions
            }
    }
}
