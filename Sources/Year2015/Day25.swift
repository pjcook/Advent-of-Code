import StandardLibraries

/// Day 25: Let It Snow.
///
/// The machine's code manuals are a grid filled diagonally. The first code is `20151125`, and each
/// following code is `previous * 252533 % 33554393`. The puzzle asks for the code at a given
/// row and column.
public struct Day25 {
    public init() {}

    private static let firstCode = 20151125
    private static let multiplier = 252533
    private static let modulus = 33554393

    /// Part 1: the code at `input`, where `x` is the column and `y` is the row (both from 1).
    ///
    /// The code at position `n` is `firstCode * multiplier^(n - 1)` modulo the modulus, so instead
    /// of generating millions of codes one by one, modular exponentiation jumps straight there.
    public func part1(_ input: Point) -> Int {
        let index = convert(point: input)
        return Self.firstCode * powerMod(Self.multiplier, index - 1, Self.modulus) % Self.modulus
    }

    /// The 1-based position in fill order of the cell at `point`.
    ///
    /// Cells are filled along diagonals going up and to the right. Diagonal `d = x + y - 1` is
    /// preceded by `d (d - 1) / 2` cells, and the cell is then `x` steps along its own diagonal.
    ///
    /// ```swift
    /// convert(point: Point(1, 1))   // 1
    /// convert(point: Point(3, 4))   // 18
    /// ```
    public func convert(point: Point) -> Int {
        let diagonal = point.x + point.y - 1
        return diagonal * (diagonal - 1) / 2 + point.x
    }

    /// The code that follows `value` in the sequence.
    public func calculate(value: Int) -> Int {
        value * Self.multiplier % Self.modulus
    }
}
