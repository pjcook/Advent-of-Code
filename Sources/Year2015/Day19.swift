import Foundation
import StandardLibraries

/// Day 19: Medicine for Rudolph.
///
/// Rudolph's medicine is a molecule built by repeatedly replacing atoms using a table of rules
/// such as `H => OH`. Part 1 counts the distinct molecules one replacement can produce; part 2
/// asks how many replacements it takes to build the medicine starting from a single `e`.
public struct Day19 {
    public init() {}

    /// Replacement rules grouped by the text they replace: `"H"` maps to `["HO", "OH"]`.
    public typealias Options = [String: [String]]

    /// Part 1: how many distinct molecules can be made with exactly one replacement?
    ///
    /// For every rule and every place its left-hand side occurs in the molecule, the occurrence is
    /// swapped for the replacement. Different rules or positions can produce the same molecule,
    /// so the results are collected in a `Set`.
    public func part1(_ input: [String]) -> Int {
        let (options, molecule) = parse(input)
        var variants = Set<String>()

        for (from, replacements) in options {
            var searchStart = molecule.startIndex

            while let range = molecule.range(of: from, range: searchStart..<molecule.endIndex) {
                for replacement in replacements {
                    variants.insert(molecule.replacingCharacters(in: range, with: replacement))
                }
                // Advance one character so overlapping occurrences (like "HH" in "HHH") are found.
                searchStart = molecule.index(after: range.lowerBound)
            }
        }

        return variants.count
    }

    /// Part 1 under its original name. It was once a faster second implementation; `part1` now
    /// uses the same approach.
    public func part1b(_ input: [String]) -> Int {
        part1(input)
    }

    /// Part 2: the fewest replacements needed to build the molecule from `e`.
    ///
    /// Working forwards from `e` explodes in size, so this works *backwards*: starting from the
    /// medicine, repeatedly replace a right-hand side with the atom it came from until only `e`
    /// remains. The number of reductions is the answer. Matching on the *reversed* molecule makes
    /// the regex pick the right-most match, and for this puzzle's rule table any chain of
    /// reductions that reaches `e` takes the same number of steps, so greedy reduction is enough.
    public func part2b(_ input: [String]) throws -> Int {
        var (reductions, molecule) = parseReductions(input)
        molecule = String(molecule.reversed())
        reductions = reductions.map { (String($0.0.reversed()), String($0.1.reversed())) }

        let pattern = "(" + reductions.map(\.0).joined(separator: "|") + ")"
        let regex = try RegularExpression(pattern: RegularExpression.Pattern(pattern))

        var count = 0
        while molecule != "e" {
            guard let match = regex.matches(in: molecule).first else { break }

            let from = try match.string(at: 0)
            if let to = reductions.first(where: { $0.0 == from })?.1 {
                molecule = molecule.replacingCharacters(in: match.range, with: to)
                count += 1
            }
        }

        return count
    }

    /// Reads the rules (`H => OH`) up to the blank line, then the molecule on the line after it.
    public func parse(_ input: [String]) -> (Options, String) {
        var options = Options()
        for (from, to) in rules(in: input) {
            options[from, default: []].append(to)
        }
        return (options, input[input.firstIndex(of: "")! + 1])
    }

    /// Like `parse`, but with each rule flipped to `(replacement, original)` for working backwards.
    public func parse2(_ input: [String]) -> ([(String, String)], String) {
        parseReductions(input)
    }

    private func parseReductions(_ input: [String]) -> ([(String, String)], String) {
        (rules(in: input).map { ($0.1, $0.0) }, input[input.firstIndex(of: "")! + 1])
    }

    /// The `(from, to)` pairs from every line before the blank separator line.
    private func rules(in input: [String]) -> [(String, String)] {
        input.prefix { !$0.isEmpty }.map { line in
            let parts = line.components(separatedBy: " => ")
            return (parts[0], parts[1])
        }
    }
}
