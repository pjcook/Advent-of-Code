import StandardLibraries

/// Day 13: Transparent Origami.
///
/// The input is a set of dots on a sheet of transparent paper, then a list of folds along a
/// horizontal (`y=`) or vertical (`x=`) line. Folding moves every dot beyond the fold line onto
/// its mirror image, `2 * line - coordinate`, and dots that land on the same place merge. Part 1
/// counts the dots after the first fold. Part 2 completes every fold, which leaves dots that
/// spell out a code, available as text from `code`.
public struct Day13 {
    public init() {}

    /// A fold line. `x(5)` is the vertical line `x=5`, which folds the right of the paper to the left.
    public enum Fold {
        case x(Int)
        case y(Int)
    }
    public typealias Points = Set<Point>
    public typealias Folds = [Fold]

    /// Part 1: the number of dots visible after only the first fold.
    public func part1(_ input: [String]) -> Int {
        let (points, folds) = parse(input)
        guard let first = folds.first else { return points.count }
        return fold(points, first).count
    }

    /// Part 2: the number of dots visible after all the folds. The letters they form can be
    /// read from `code`.
    public func part2(_ input: [String]) -> Int {
        foldAll(input).count
    }

    /// The dots after all the folds drawn as text, with `#` for a dot and `.` for empty paper.
    public func code(_ input: [String]) -> String {
        render(foldAll(input))
    }

    private func foldAll(_ input: [String]) -> Points {
        let (points, folds) = parse(input)
        return folds.reduce(points) { fold($0, $1) }
    }

    /// Reflects every dot beyond the fold line to the other side. Dots are never on the line.
    private func fold(_ points: Points, _ fold: Fold) -> Points {
        Set(points.map { point in
            switch fold {
            case let .x(line) where point.x > line: Point(2 * line - point.x, point.y)
            case let .y(line) where point.y > line: Point(point.x, 2 * line - point.y)
            default: point
            }
        })
    }

    /// Parses `x,y` dots, a blank line, then `fold along x=5` style instructions.
    public func parse(_ input: [String]) -> (Points, Folds) {
        var points = Points()
        var folds = Folds()

        for line in input where !line.isEmpty {
            if line.hasPrefix("fold along ") {
                let split = line.dropFirst("fold along ".count).split(separator: "=")
                guard split.count == 2, let value = Int(split[1]) else { continue }
                folds.append(split[0] == "x" ? .x(value) : .y(value))
            } else {
                let split = line.split(separator: ",").compactMap { Int($0) }
                guard split.count == 2 else { continue }
                points.insert(Point(split[0], split[1]))
            }
        }

        return (points, folds)
    }

    /// Draws the dots as lines of text covering the area from the smallest to the largest dot.
    private func render(_ points: Points) -> String {
        guard !points.isEmpty else { return "" }
        let xs = points.map(\.x)
        let ys = points.map(\.y)

        return (ys.min()!...ys.max()!).map { y in
            String((xs.min()!...xs.max()!).map { x in points.contains(Point(x, y)) ? "#" : "." })
        }.joined(separator: "\n")
    }
}
