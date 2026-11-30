/// Day 16: Flawed Frequency Transmission.
///
/// The Flawed Frequency Transmission algorithm repeatedly transforms a list of digits. In each
/// phase, output digit `i` (counting from 1) is the last digit of the sum of every input digit
/// multiplied by the repeating pattern `0, 1, 0, -1`, with each pattern value repeated `i`
/// times and the very first value skipped.
///
/// Part 1 applies 100 phases to the real signal. Part 2 repeats the signal 10,000 times and reads
/// eight digits from an offset far into it, which is far too long for the direct calculation; but
/// because the offset is in the second half of the list, `resolve2` can use a shortcut.
public final class FFT {
    /// The pattern each phase's weights come from.
    public let basePattern = [0, 1, 0, -1]
    public var input = [Int]()
    public var output = [Int]()

    public init(_ input: [Int]) {
        self.input = input
    }

    /// Part 2 shortcut: applies `phases` phases assuming only the last half of the signal matters.
    ///
    /// For an output digit in the second half of the list, every weight before its position is 0
    /// and every weight from its position onwards is 1 (the `1` run is longer than the rest of
    /// the list). So each output digit is just the sum of the input from its own position to the
    /// end. Sums like that can be computed for every position in one backwards pass by starting
    /// with the total and subtracting each digit as we move past it, making each phase linear.
    ///
    /// The input must already have been cut down to start at an offset beyond the halfway point.
    public func resolve2(phases: Int) -> [Int] {
        output = (1...phases)
            .reduce(input) { values, _ -> [Int] in
                var total = values.reduce(0, +)
                return values.map { value in
                    defer { total -= value }
                    return total % 10
                }
            }
        return output
    }

    /// Part 1: applies `phases` full phases of the algorithm, leaving the result in `output`.
    ///
    /// Digit `i` is the sum of alternating blocks of `i + 1` input digits: add the first block,
    /// skip one, subtract one, skip one, and repeat. Prefix sums make each block's total a single
    /// subtraction, so a phase needs `n / 1 + n / 2 + ...` block sums (about `n log n`) rather
    /// than `n^2` multiplications.
    public func resolve(phases: Int) -> [Int] {
        for _ in 0..<phases {
            output = applyPhase(to: input)
            input = output
        }

        return output
    }

    /// The eight digits of `output` beginning at `startIndex`, as a single number.
    public func result(_ startIndex: Int) -> Int {
        output[startIndex..<startIndex + 8].reduce(0) { $0 * 10 + $1 }
    }

    /// The pattern value applied to input digit `x` when calculating output digit `y`
    /// (both counted from 0).
    ///
    /// Each base pattern value is repeated `y + 1` times and the first value is skipped, which is
    /// the same as looking up `(x + 1) / (y + 1)` in the repeating pattern.
    public func multiplier(_ y: Int, _ x: Int) -> Int {
        basePattern[((x + 1) / (y + 1)) % basePattern.count]
    }

    /// One phase of the algorithm.
    private func applyPhase(to values: [Int]) -> [Int] {
        let length = values.count
        var prefix = [Int](repeating: 0, count: length + 1)
        for (index, value) in values.enumerated() {
            prefix[index + 1] = prefix[index] + value
        }

        return (0..<length).map { position in
            let blockSize = position + 1
            var total = 0
            var start = position
            var blockNumber = 0
            while start < length {
                let sum = prefix[min(start + blockSize, length)] - prefix[start]
                switch blockNumber % 4 {
                case 0: total += sum
                case 2: total -= sum
                default: break
                }
                start += blockSize
                blockNumber += 1
            }
            return abs(total) % 10
        }
    }
}
