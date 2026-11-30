/// Day 16: Permutation Promenade.
///
/// Sixteen programs stand in a line and perform a "dance" made of three kinds of move: spin the
/// line, swap two positions, or swap two named programs. Part 1 performs the dance once. Part 2
/// repeats it a billion times, which is only feasible because the line must eventually return to
/// its starting order, so only one cycle has to be simulated.
public struct Day16 {
    public init() {}

    /// Part 1: the order of the programs after one dance.
    public func part1(_ input: String, list: String) -> String {
        String(dance(parse(input), programs: Array(list)))
    }

    /// Part 2: the order of the programs after `count` dances.
    ///
    /// The dance is a fixed shuffle, so the sequence of line-ups it produces repeats once it comes
    /// back to the starting line-up. Recording each line-up as it appears finds the length of the
    /// cycle, and the line-up after `count` dances is then the one at `count % cycleLength`.
    public func part2(_ input: String, list: String, count: Int) -> String {
        let operations = parse(input)
        var programs = Array(list)
        var lineUps = [String]()
        var seen = Set<String>()

        for _ in 0..<count {
            let lineUp = String(programs)
            if !seen.insert(lineUp).inserted {
                return lineUps[count % lineUps.count]
            }
            lineUps.append(lineUp)
            programs = dance(operations, programs: programs)
        }

        return String(programs)
    }

    /// Performs every move of the dance once, in order.
    private func dance(_ operations: [Move], programs: [Character]) -> [Character] {
        var programs = programs

        for operation in operations {
            switch operation {
            case let .spin(size):
                let split = programs.count - size % programs.count
                programs = Array(programs[split...] + programs[..<split])

            case let .exchange(a, b):
                programs.swapAt(a, b)

            case let .partner(a, b):
                if let indexA = programs.firstIndex(of: a), let indexB = programs.firstIndex(of: b) {
                    programs.swapAt(indexA, indexB)
                }
            }
        }

        return programs
    }

    /// A single dance move.
    enum Move {
        /// `sX`: the last X programs move to the front.
        case spin(Int)
        /// `xA/B`: the programs at positions A and B swap places.
        case exchange(Int, Int)
        /// `pA/B`: the programs named A and B swap places.
        case partner(Character, Character)

        init?(_ input: String) {
            guard let kind = input.first else { return nil }
            let arguments = input.dropFirst()

            switch kind {
            case "s":
                guard let size = Int(arguments) else { return nil }
                self = .spin(size)
            case "x":
                let positions = arguments.split(separator: "/").compactMap { Int($0) }
                guard positions.count == 2 else { return nil }
                self = .exchange(positions[0], positions[1])
            case "p":
                let names = arguments.split(separator: "/").compactMap(\.first)
                guard names.count == 2 else { return nil }
                self = .partner(names[0], names[1])
            default:
                return nil
            }
        }
    }
}

extension Day16 {
    func parse(_ input: String) -> [Move] {
        input.split(separator: ",").compactMap { Move(String($0)) }
    }
}
