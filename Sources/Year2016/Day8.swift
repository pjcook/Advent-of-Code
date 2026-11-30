import StandardLibraries

/// Day 8: Two-Factor Authentication.
///
/// A small 50x6 screen is controlled by `rect`, `rotate row` and `rotate column` instructions.
/// Running them is a direct simulation on a grid; rotating a line of pixels is just moving its
/// last `n` items to the front, wrapping round.
public struct Day8 {
    public init() {}

    /// Part 1: how many pixels are lit after all the instructions.
    public func part1(_ input: [String]) -> Int {
        litPixels(after: input)
    }

    /// Part 2: the screen spells out a code in letters. Reading the display is a human task, so
    /// the number of lit pixels is returned again for the test to check.
    public func part2(_ input: [String]) -> Int {
        litPixels(after: input)
    }

    private func litPixels(after input: [String]) -> Int {
        var grid = Grid<String>(size: Point(50, 6), fill: ".")

        for line in input {
            switch parse(line) {
            case let .rect(size):
                for x in 0..<size.x {
                    for y in 0..<size.y {
                        grid[x, y] = "#"
                    }
                }

            case let .rotateRow(rowID, distance):
                let row = rotated(grid.row(at: rowID), by: distance)
                for (x, pixel) in row.enumerated() {
                    grid[x, rowID] = pixel
                }

            case let .rotateCol(colID, distance):
                let column = rotated(grid.column(at: colID), by: distance)
                for (y, pixel) in column.enumerated() {
                    grid[colID, y] = pixel
                }
            }
        }

        return grid.items.count { $0 == "#" }
    }

    /// Shifts items towards the end by `distance`, wrapping the last ones round to the front.
    private func rotated(_ line: [String], by distance: Int) -> [String] {
        let shift = distance % max(line.count, 1)
        return Array(line.suffix(shift) + line.dropLast(shift))
    }

    enum Instruction {
        case rect(Point)
        case rotateRow(Int, Int)
        case rotateCol(Int, Int)
    }
}

extension Day8 {
    private static let rect = try! RegularExpression(pattern: #"^rect (\d+)x(\d+)$"#)
    private static let rotateRow = try! RegularExpression(pattern: #"^rotate row y=(\d+) by (\d+)$"#)
    private static let rotateColumn = try! RegularExpression(pattern: #"^rotate column x=(\d+) by (\d+)$"#)

    /// Reads `rect AxB`, `rotate row y=A by B` or `rotate column x=A by B`.
    func parse(_ input: String) -> Instruction {
        if let match = try? Self.rect.match(input), let x = try? match.integer(at: 0), let y = try? match.integer(at: 1) {
            return .rect(Point(x, y))
        }
        if let match = try? Self.rotateRow.match(input), let row = try? match.integer(at: 0), let by = try? match.integer(at: 1) {
            return .rotateRow(row, by)
        }
        if let match = try? Self.rotateColumn.match(input), let column = try? match.integer(at: 0), let by = try? match.integer(at: 1) {
            return .rotateCol(column, by)
        }
        return .rect(.zero)
    }
}
