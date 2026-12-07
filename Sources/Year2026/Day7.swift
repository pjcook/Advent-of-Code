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

    /// Part 2: not yet solved.
    public func part2(_ input: [String]) -> Point {
        let map = Map(instructions: parse(input))
        return map.solve(for: "X")
    }
}

extension Day7 {
    func solve(from: Instruction, with instructions: [String: [Instruction]]) -> Point {
        let options = instructions[ from.id]!
        let instruction = options.first!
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
        private var instructions:[Instruction] = []
        private var cache = [String: Instruction]()

        init(instructions: [String : [Instruction]]) {
            for options in instructions.values {
                for option in options {
                    self.instructions.append(option)
                }
            }
        }

        func solve(for id: String) -> Point {
            find(with: id).map {
                print($0)
            }
            return .zero
        }

        func find(with id: String) -> [Instruction] {
            instructions.filter { $0.id == id || $0.matches(id: id) }
        }

        func solve1(for id: String) -> Point {
            reduceInstructions()

            guard let x = cache[id] else {
                fatalError()
            }

            guard let point = x.point else {
                fatalError()
            }

            return point
        }

        fileprivate func remove(_ instruction: Day7.Instruction) {
            if let index = instructions.firstIndex(where: { instruction == $0 }) {
                instructions.remove(at: index)
            }
        }
        
        func fetchAndRemoveSolvedInstructions() -> [Instruction] {
            let toProcess = instructions.filter {
                $0.point != nil
            }

            for instruction in toProcess {
                remove(instruction)
                cache[instruction.id] = instruction
            }

            return toProcess
        }

        func reduceInstructions() {
            var toProcess = fetchAndRemoveSolvedInstructions()

            while !toProcess.isEmpty {
                let instruction = toProcess.removeFirst()
                let matches = instructions.filter {
                    $0.matches(id: instruction.id)
                }

                for match in matches {
                    if replacePoints(for: match, with: instruction) {
                        cache[match.id] = match
                        remove(match)
                    }
                }

                for match in instructions.filter({ cache.keys.contains($0.id) }) {
                    switch match.command {
                        case .at(_):
                            continue
                        case let .from(point, a):
                            guard let instruction = cache[match.id] else { continue }
                            if !cache.keys.contains(a), let matchPoint = instruction.point {
                                cache[a] = Instruction(id: a, command: .at(matchPoint - point))
                                remove(match)
                            }
                        case let .between(a, b):
                            guard let instruction = cache[match.id] else { continue }
                            let instructionA = cache[a]
                            let instructionB = cache[b]
                            if instructionA != nil, instructionB != nil {
                                remove(match)
                            } else if let instructionA, instructionB == nil, let pointA = instructionA.point, let point = instruction.point {
                                let diff = point - pointA
                                cache[b] = Instruction(id: b, command: .at(point + diff))
                                remove(match)
                            } else if let instructionB, instructionA == nil, let pointB = instructionB.point, let point = instruction.point {
                                let diff = point - pointB
                                cache[b] = Instruction(id: a, command: .at(point + diff))
                                remove(match)
                            }
                    }
                }

                if toProcess.isEmpty {
                    toProcess = fetchAndRemoveSolvedInstructions()
                }
            }
        }

        func replacePoints(for instruction: Instruction, with: Instruction) -> Bool {
            switch instruction.command {
                case .at(_):
                    return true
                case let .from(point, label):
                    if label == with.id, let withPoint = with.point {
                        let position = point + withPoint
                        instruction.command = .at(position)
                        return true
                    }
                case let .between(a, b):
                    if a == with.id, let instructionB = cache[b], let point1 = with.point, let point2 = instructionB.point {
                        let diff = point1 + point2
                        let position = point1 + Point(diff.x / 2, diff.y / 2)
                        instruction.command = .at(position)
                        return true
                    } else if b == with.id, let instructionA = cache[a], let point1 = with.point, let point2 = instructionA.point {
                        let diff = point1 + point2
                        let position = point1 + Point(diff.x / 2, diff.y / 2)
                        instruction.command = .at(position)
                        return true
                    }
            }
            return false
        }
    }

    enum Command: Equatable {
        case at(Point)
        case from(Point, String)
        case between(String, String)
    }

    final class Instruction: Equatable, CustomStringConvertible{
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

        var description: String {
            "\(id):\(command)"
        }

        var point: Point? {
            switch command {
                case let .at(point):
                    return point
                default:
                    return nil
            }
        }

        func matches(id: String) -> Bool {
            if self.id == id {
                return true
            }

            switch command {
                case .at(_):
                    return true
                case let .from(_, a):
                    return a == id
                case let .between(a, b):
                    return [a,b].contains(id)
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
