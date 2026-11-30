import StandardLibraries

/// Day 3: Binary Diagnostic.
///
/// The diagnostic report is a list of equal-length binary numbers. Part 1 builds the gamma rate
/// from the most common bit in each column (epsilon is its bitwise opposite). Part 2 repeatedly
/// filters the list column by column, keeping the rows with the most (oxygen) or least (CO2)
/// common bit, until one row remains.
///
/// Numbers are kept as strings so leading zeros are not lost. `Day3b` is an alternative that
/// works on arrays of integers.
public struct Day3 {
    public init() {}

    /// The gamma and epsilon rates from the power consumption diagnostic.
    public struct Diagnostic {
        public let gammaRate: Int
        public let epsilonRate: Int
    }

    /// Part 1: the power consumption, which is the gamma rate multiplied by the epsilon rate.
    public func part1(_ input: [String]) -> Int {
        let diagnostic = calculateGammaAndEpsilon(input)
        return diagnostic.gammaRate * diagnostic.epsilonRate
    }

    /// Part 2: the life support rating, which is the oxygen generator rating multiplied by the
    /// CO2 scrubber rating.
    public func part2(_ input: [String]) -> Int {
        calculateOxygenGeneratorRating(input) * calculateCO2ScrubberRating(input)
    }

    /// The oxygen generator rating: keep the rows whose bit matches the most common bit in each
    /// column in turn. If 0 and 1 are equally common, keep the rows with a 1.
    public func calculateOxygenGeneratorRating(_ input: [String]) -> Int {
        rating(of: input, keepingMostCommon: true)
    }

    /// The CO2 scrubber rating: keep the rows whose bit matches the least common bit in each
    /// column in turn. If 0 and 1 are equally common, keep the rows with a 0.
    public func calculateCO2ScrubberRating(_ input: [String]) -> Int {
        rating(of: input, keepingMostCommon: false)
    }

    /// Gamma uses the most common bit of each column; epsilon uses the least common, which is
    /// simply the opposite bit.
    public func calculateGammaAndEpsilon(_ input: [String]) -> Diagnostic {
        var gamma = ""
        var epsilon = ""

        for column in 0..<(input.first?.count ?? 0) {
            let mostCommonIsOne = onesCount(in: column, of: input) > input.count - onesCount(in: column, of: input)
            gamma.append(mostCommonIsOne ? "1" : "0")
            epsilon.append(mostCommonIsOne ? "0" : "1")
        }

        return Diagnostic(gammaRate: gamma.binary ?? 0, epsilonRate: epsilon.binary ?? 0)
    }

    /// Filters the rows column by column until a single row remains, returning its value.
    ///
    /// The two ratings differ only in whether the rows kept share the most or the least common
    /// bit. With a tie, the most common bit is taken to be 1, so the least common is 0. Returns -1
    /// if the rows are never narrowed down to exactly one.
    private func rating(of input: [String], keepingMostCommon: Bool) -> Int {
        var remaining = input

        for column in 0..<(input.first?.count ?? 0) {
            let ones = onesCount(in: column, of: remaining)
            let mostCommonIsOne = ones >= remaining.count - ones
            let keepOne = mostCommonIsOne == keepingMostCommon
            remaining = remaining.filter { ($0[column] == "1") == keepOne }

            if remaining.count == 1 {
                return remaining[0].binary ?? -1
            }
        }
        return -1
    }

    /// The number of rows with a 1 in the given column.
    private func onesCount(in column: Int, of rows: [String]) -> Int {
        rows.count { $0[column] == "1" }
    }
}
