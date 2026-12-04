import StandardLibraries

/// Day 4 of Advent of Code 2026.
///
/// Awaiting a solution: this is a placeholder template and both parts currently return `0`.
public struct Day4 {
    public init() {}

    /// Part 1: not yet solved.
    public func part1(_ input: [String]) -> Int {
        input.reduce(0) { $0 + cost(of: $1) }
    }

    /// Part 2: not yet solved.
    public func part2(_ input: [String]) -> Int {
        cost(of: input.joined())
    }
}

public extension Day4 {
    func cost(of barcode: String) -> Int {
        // fill in barcodes with colours: red (r), orange (o), yellow (y), green (g), blue (b), and violet (v)
        // ["r","o","y","g","b","v"]
        // missing colour == "?"

        // Any barcode with a single character or all ? == 1
        let characters = barcode.reduce(into: [Character: Int]()) { $0[$1, default: 0] += 1 }
        if characters["?"] != nil, characters.count <= 2 {
            return 1
        }

        // Any barcode with only a single none ? character also costs only 1
        if characters.count == 1 {
            return 1
        }

        // check any other barcode with no ?
        if characters["?"] == nil {
            print(barcode)
        }

        return findRepeatingPattern(for: barcode).count
    }

    func findRepeatingPattern(for barcode: String) -> String {
        for i in 2...barcode.count {
            let pattern = String(barcode.prefix(i))
            let result = isPatternValid(pattern: pattern, for: barcode)
            if result.0 {
                return result.1
            }
        }

        return barcode
    }

    func isPatternValid(pattern: String, for barcode: String) -> (Bool, String) {
        let parts = barcode.chunks(ofCount: pattern.count)
        var patternAdjusted = pattern

        for part in parts {
            guard let merged = merge(a: patternAdjusted, b: String(part)) else {
                return (false, patternAdjusted)
            }
            patternAdjusted = merged
            if isPartsEqual(a: String(part), b: patternAdjusted) == false {

                return (false, patternAdjusted)
            }
        }

        return (true, patternAdjusted)
    }

    func isPartsEqual(a: String, b: String) -> Bool {
        for (c,d) in zip(Array(a), Array(b)) {
            if c == "?" {
                continue
            } else if d == "?" {
                continue
            } else if c != d {
                return false
            }
        }
        return true
    }

    func merge(a: String, b: String) -> String? {
        var output = ""
        for (c, d) in zip(Array(a), Array(b)) {
            if c == d {
                output.append(c)
            } else if c == "?", d == "?" {
                output.append(c)
            } else if c == "?", d != "?" {
                output.append(d)
            } else if c != "?", d == "?" {
                output.append(c)
            } else {
                return nil
            }
        }
        if output.count < max(a.count, b.count) {
            if a.count > b.count {
                output.append(String(a.suffix(a.count - output.count)))
            } else {
                output.append(String(b.suffix(b.count - output.count)))
            }
        }
        return output
    }
}
