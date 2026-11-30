import StandardLibraries

/// Day 19: Tractor Beam.
///
/// A drone program is given an `x, y` coordinate and reports 1 if that point is pulled by the
/// tractor beam, or 0 if not. The program halts after each answer, so every probe runs a fresh
/// copy of it. Part 1 counts the affected points in a 50x50 area; part 2 finds where a 100x100
/// square first fits entirely inside the beam.
public struct Day19 {
    public init() {}

    /// Part 1: the number of points in the 50x50 area closest to the emitter that are in the beam.
    public func part1(_ input: [Int]) -> Int {
        let beam = TractorBeam(program: input)
        var count = 0
        for y in 0..<50 {
            for x in 0..<50 where beam.isPulling(x: x, y: y) {
                count += 1
            }
        }
        return count
    }

    /// Part 2: `x * 10000 + y` for the top-left corner of the closest 100x100 square in the beam.
    ///
    /// The beam is a widening cone from the emitter, so its left edge only ever moves right as
    /// `y` increases. That lets us walk down the rows tracking the left edge, rather than scanning
    /// every point. If a square has its bottom-left corner at the beam's left edge on row `y`,
    /// its top-right corner is at `(x + 99, y - 99)`: the beam is narrow enough that the square fits
    /// exactly when that corner is also in the beam, because every point between the two corners
    /// lies inside the cone. The first row where this holds gives the closest square.
    ///
    /// - Returns: The encoded answer, or `-1` if no square is found within 10,000 rows.
    public func part2(_ input: [Int]) -> Int {
        let beam = TractorBeam(program: input)
        let size = 100
        var leftEdge = 0

        for y in 0..<10_000 {
            // Rows near the emitter can be empty, so allow a generous search for the first hit.
            guard let x = (leftEdge...(leftEdge + 10 * (y + 1))).first(where: { beam.isPulling(x: $0, y: y) }) else {
                continue
            }
            leftEdge = x

            if y >= size - 1, beam.isPulling(x: x + size - 1, y: y - (size - 1)) {
                return x * 10_000 + (y - (size - 1))
            }
        }

        return -1
    }
}

/// The drone program, which answers whether a single point is in the beam.
private struct TractorBeam {
    let runner: IntcodeRunner

    init(program: [Int]) {
        runner = IntcodeRunner(program: program)
    }

    /// Whether the point `(x, y)` is pulled by the beam.
    func isPulling(x: Int, y: Int) -> Bool {
        runner.run(inputs: [x, y]).first == 1
    }
}
