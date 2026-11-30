import Foundation
import StandardLibraries

/// Day 5: How About a Nice Game of Chess?
///
/// The door ID plus an increasing number is hashed with MD5; hashes whose hex form starts with five
/// zeroes reveal a password character. Finding them is brute force, so the search is split into
/// batches that are hashed in parallel, then handed back in index order (the order matters, as the
/// first matches found are the ones that count).
public struct Day5 {
    public init() {}

    /// Part 1: the sixth hex digit of each of the first eight interesting hashes, in order.
    public func part1(_ input: String) -> String {
        String(interestingHashes(for: input).prefix(8).map { Array($0)[5] })
    }

    /// Part 2: the sixth digit is a position (0-7) and the seventh is the character to put there.
    /// Only the first hash for each valid position counts, and invalid positions are skipped.
    public func part2(_ input: String) -> String {
        var password = [Character?](repeating: nil, count: 8)
        var remaining = 8

        for hash in interestingHashes(for: input) {
            let digits = Array(hash)
            guard let position = digits[5].wholeNumberValue, password.indices.contains(position),
                  password[position] == nil else { continue }
            password[position] = digits[6]
            remaining -= 1
            if remaining == 0 { break }
        }

        return String(password.compactMap { $0 })
    }
}

extension Day5 {
    private static let batchSize = 200_000

    /// Every hash of `input` plus an increasing index (starting at 1) that begins with five zeroes,
    /// in index order, produced lazily one batch at a time so the search stops once enough have
    /// been consumed.
    private func interestingHashes(for input: String) -> some Sequence<String> {
        var batchStart = 1
        return sequence(state: [String]()) { (pending: inout [String]) -> String? in
            while pending.isEmpty {
                pending = hashes(for: input, from: batchStart, count: Day5.batchSize)
                pending.reverse()
                batchStart += Day5.batchSize
            }
            return pending.popLast()
        }
    }

    /// The matching hashes for indexes `start..<start + count`, in index order.
    ///
    /// The range is cut into equal chunks that are hashed concurrently. Each chunk writes only its
    /// own slot of `results`, so concatenating the slots restores index order.
    private func hashes(for input: String, from start: Int, count: Int) -> [String] {
        let chunks = 16
        let chunkSize = count / chunks
        nonisolated(unsafe) var results = [[String]](repeating: [], count: chunks)
        let lock = NSLock()

        DispatchQueue.concurrentPerform(iterations: chunks) { chunk in
            var found = [String]()
            for index in (start + chunk * chunkSize)..<(start + (chunk + 1) * chunkSize) {
                let value = input + String(index)
                if md5HasLeadingZeros(value, count: 5) {
                    found.append(generateMD5Hash(for: value))
                }
            }
            lock.withLock { results[chunk] = found }
        }

        return results.flatMap { $0 }
    }
}
