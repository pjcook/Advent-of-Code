import StandardLibraries

/// Day 10: Cathode-Ray Tube.
///
/// A simple CPU has one register `X` (starting at 1) and two instructions: `noop` takes one cycle
/// and `addx` takes two, adding to `X` only once it finishes. Part 1 samples the signal strength
/// (cycle number times `X`) at certain cycles. Part 2 uses `X` as the horizontal position of a
/// 3-pixel-wide sprite on a 40x6 CRT, drawing a pixel each cycle where the sprite covers it.
/// Both parts need the value of `X` during every cycle, which is computed up front.
public struct Day10 {
    public init() {}

    /// Part 1: the sum of the signal strengths during cycles 20, 60, 100, 140, 180 and 220.
    public func part1(_ input: [String]) -> Int {
        let registers = registerValues(parse(input))
        return [20, 60, 100, 140, 180, 220]
            .filter { $0 <= registers.count }
            .reduce(0) { $0 + $1 * registers[$1 - 1] }
    }

    /// Part 2: draws the 40x6 screen, which spells out eight capital letters.
    ///
    /// The pixel for a cycle is lit when the sprite (`X - 1 ... X + 1`) overlaps the CRT column
    /// being drawn. The rendering is printed and also returned.
    @discardableResult
    public func part2(_ input: [String]) -> [String] {
        let registers = registerValues(parse(input))
        let lines = stride(from: 0, to: min(registers.count, 240), by: 40).map { start in
            String(registers[start..<min(start + 40, registers.count)].enumerated().map { column, x in
                abs(column - x) <= 1 ? "#" : "."
            })
        }

        print()
        lines.forEach { print($0) }
        print()
        return lines
    }

    /// Reads `noop` and `addx N` lines into instructions.
    public func parse(_ input: [String]) -> [Instruction] {
        input.compactMap { line in
            let components = line.split(separator: " ")
            switch components.first {
            case "noop": return .noop
            case "addx": return components.count == 2 ? Int(components[1]).map(Instruction.addx) : nil
            default: return nil
            }
        }
    }

    /// The value of `X` during each cycle, where index 0 is cycle 1.
    ///
    /// An `addx` spans two cycles during which `X` still has its old value; the addition lands
    /// at the end of the second.
    private func registerValues(_ program: [Instruction]) -> [Int] {
        var values = [Int]()
        var x = 1

        for instruction in program {
            switch instruction {
            case .noop:
                values.append(x)
            case .addx(let amount):
                values.append(x)
                values.append(x)
                x += amount
            }
        }

        return values
    }

    /// A CPU instruction.
    public enum Instruction {
        case addx(Int)
        case noop
    }
}
