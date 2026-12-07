import StandardLibraries

/// Day 7 of Advent of Code 2026.
///
/// Awaiting a solution: this is a placeholder template and both parts currently return `0`.
public struct Day7 {
    public init() {}

    /// Part 1: not yet solved.
    public func part1(_ input: [String]) -> Point {
        let map = Map(instructions: parse(input))
        return map.solve(from: "SHOVEL")
    }

    /// Part 2: not yet solved.
    public func part2(_ input: [String]) -> Point {
        let map = Map(instructions: parse(input))
        return map.solve(from: "X")
    }
}

extension Day7 {
    func solve(from: Instruction, with instructions: [String: Instruction]) -> Point {
        switch from.command {
            case let .at(point):
                return point
            case let .from(point, a):
                return solve(from: instructions[a]!, with: instructions) + point
            case let .between(a, b):
                let pointB = solve(from: instructions[b]!, with: instructions)
                let pointA = solve(from: instructions[a]!, with: instructions)
                let diff = pointB - pointA
                return pointB - Point(diff.x / 2, diff.y / 2)
        }
    }
}

extension Day7 {
    final class Map {
        private var instructions: [String: [Instruction]]

        init(instructions: [String : [Instruction]]) {
            self.instructions = instructions
        }

        func solve(from id: String) -> Point {
            let instruction = instruction(for: id)
            switch instruction.command {
                case let .at(point):
                    return point
                case let .from(point, a):
                    let result = solve(from: a) + point
                    instructions[id] = [Instruction(id: id, command: .at(result))]
                    return result
                case let .between(a, b):
                    let pointB = solve(from: b)
                    let pointA = solve(from: a)
                    let diff = pointB - pointA
                    let result = pointB - Point(diff.x / 2, diff.y / 2)
                    instructions[id] = [Instruction(id: id, command: .at(result))]
                    return result
            }
        }

        func instruction(for id: String) -> Instruction {
            instructions[id]?.first ?? resolve(with: id)
        }

        func resolve(with id: String) -> Instruction {
            var toProcess: [Instruction] = []

            for options in instructions.values {
                for instruction in options {
                    switch instruction.command {
                        case .at:
                            continue
                        case let .from(point, a):
                            if a == id {
                                toProcess.append(instruction)
                            }
                        case let .between(a, b):
                            if a == id {
                                toProcess.append(instruction)
                            } else if b == id {
                                toProcess.append(instruction)
                            }
                    }
                }
            }

            return Instruction(id: "", command: .at(.zero))
        }
    }

    enum Command {
        case at(Point)
        case from(Point, String)
        case between(String, String)
    }

    struct Instruction {
        let id: String
        let command: Command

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
