/// Day 14: Extended Polymerization.
///
/// A polymer template is grown in steps by pair insertion rules such as `CH -> B`, which insert
/// `B` between every adjacent `C` and `H` simultaneously. The answer is the count of the most
/// common element minus the count of the least common after a number of steps.
///
/// `part1` builds the polymer literally, which is fine for 10 steps but doubles in length each
/// step. `part2` notices that only how many times each pair occurs matters, since a pair `AB`
/// with the rule `AB -> C` always becomes one `AC` and one `CB`, so it scales to 40 steps.
public struct Day14 {
    public init() {}

    /// Part 1 (naive): grows the actual polymer for `steps` steps.
    ///
    /// Use `part2` for large numbers of steps, since it works for both parts.
    public func part1(_ input: [String], steps: Int) -> Int {
        var (template, rules) = parse(input)

        for _ in 0..<steps {
            var i = 1
            // Walk the pairs of (previous, current) element, inserting the new element between
            // them. After an insertion skip past the inserted element so it isn't paired this step.
            while i < template.count {
                if let element = rules[template[i - 1] + template[i]] {
                    template.insert(element, at: i)
                    i += 1
                }
                i += 1
            }
        }

        var counts = [String: Int]()
        for element in template {
            counts[element, default: 0] += 1
        }
        return spread(of: counts)
    }

    /// Part 2: counts how many times each pair of elements occurs instead of building the polymer.
    ///
    /// Each pair `AB` that occurs `n` times with the rule `AB -> C` creates `n` new `C` elements,
    /// and is replaced by `n` of `AC` and `n` of `CB`. Elements are counted as they are created,
    /// so no pass over the polymer is needed at the end.
    public func part2(_ input: [String], steps: Int) -> Int {
        let (template, rules) = parse(input)
        guard let first = template.first else { return 0 }

        // The first element is not the second half of any pair, so count it separately.
        var counts = [first: 1]
        var pairCounts = [String: Int]()
        for i in 1..<template.count {
            counts[template[i], default: 0] += 1
            pairCounts[template[i - 1] + template[i], default: 0] += 1
        }

        for _ in 0..<steps {
            var newPairCounts = [String: Int]()
            for (pair, count) in pairCounts {
                guard let element = rules[pair] else {
                    // No rule for this pair, so nothing is inserted and the pair carries on.
                    newPairCounts[pair, default: 0] += count
                    continue
                }
                counts[element, default: 0] += count
                newPairCounts[String(pair.prefix(1)) + element, default: 0] += count
                newPairCounts[element + String(pair.suffix(1)), default: 0] += count
            }
            pairCounts = newPairCounts
        }

        return spread(of: counts)
    }

    /// The count of the most common element minus the count of the least common.
    private func spread(of counts: [String: Int]) -> Int {
        guard let most = counts.values.max(), let least = counts.values.min() else { return 0 }
        return most - least
    }

    /// Parses the template (one element per string) and the insertion rules, keyed by the pair.
    ///
    /// The first line is the template, then a blank line, then rules such as `CH -> B`.
    public func parse(_ input: [String]) -> ([String], [String: String]) {
        guard let first = input.first else { return ([], [:]) }
        let template = first.map { String($0) }

        var rules = [String: String]()
        for line in input.dropFirst() where !line.isEmpty {
            let split = line.components(separatedBy: " -> ")
            guard split.count == 2 else { continue }
            rules[split[0]] = split[1]
        }
        return (template, rules)
    }
}
