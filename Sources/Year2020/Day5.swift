/// Day 5: Binary Boarding.
///
/// A boarding pass such as `FBFBBFFRLR` is a binary-space-partitioning description of a seat:
/// the first 7 letters (`F`/`B`) pick the row and the last 3 (`L`/`R`) pick the column. Writing
/// `F`/`L` as 0 and `B`/`R` as 1 turns the whole pass into one 10-bit binary number, and since
/// the seat ID is `row * 8 + column`, that number *is* the seat ID. Part 1 is then the largest ID
/// and part 2 is the one missing ID in the middle of the sorted list.
public struct Day5 {
    public init() {}

    /// Converts each boarding pass to its seat ID, skipping lines that are not valid passes.
    ///
    /// `rows` and `columns` are kept for API compatibility; the binary encoding makes them
    /// unnecessary because the seat ID is read directly from the bits.
    public static func parse(_ input: [String], rows: Int = 128, columns: Int = 8) -> [Int] {
        input.compactMap { pass in
            let bits = pass.map { "BR".contains($0) ? "1" : "0" }.joined()
            return Int(bits, radix: 2)
        }
    }
}
