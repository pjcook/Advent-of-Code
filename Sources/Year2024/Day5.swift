import StandardLibraries

/// A page ordering rule: page `first` must be printed before page `second`.
struct Rule {
    let first: Int
    let second: Int
    let ruleSet: Set<Int>

    init(first: Int, second: Int) {
        self.first = first
        self.second = second
        ruleSet = Set([first, second])
    }
}

/// One update: the pages to print, in order.
struct Pages: Equatable {
    let pages: [Int]
    let pageSet: Set<Int>
    let middle: Int

    init(pages: [Int]) {
        self.pages = pages
        pageSet = Set(pages)
        middle = pages[pages.count / 2]
    }
}

/// Day 5: Print Queue.
///
/// The input lists ordering rules (`47|53`) followed by page updates. A rule only applies to an
/// update that contains both pages. Part 1 sums the middle page of the updates that already obey
/// every applicable rule. Part 2 reorders the updates that do not, and sums their middle pages.
public struct Day5 {
    public init() {}

    /// Part 1: the sum of the middle pages of the correctly ordered updates.
    public func part1(_ input: [String]) -> Int {
        let (rules, updates) = parse(input)
        return updates
            .filter { isValid(page: $0.pages, rules: applicableRules(rules, to: $0)) }
            .reduce(0) { $0 + $1.middle }
    }

    /// Part 2: the sum of the middle pages of the incorrectly ordered updates, after fixing them.
    public func part2(_ input: [String]) -> Int {
        let (rules, updates) = parse(input)

        return updates.reduce(0) { total, update in
            let applicable = applicableRules(rules, to: update)
            guard !isValid(page: update.pages, rules: applicable) else { return total }
            let fixed = fixPage(page: update, with: applicable)
            return total + fixed[fixed.count / 2]
        }
    }
}

extension Day5 {
    /// The rules whose two pages are both in the update.
    private func applicableRules(_ rules: [Rule], to update: Pages) -> [Rule] {
        rules.filter { $0.ruleSet.isSubset(of: update.pageSet) }
    }

    /// Puts an update into a valid order by repeatedly swapping the pages of any broken rule.
    ///
    /// Every swap fixes one violated pair, and the rules are consistent for the pages of an
    /// update, so the loop settles on a valid order. `rules` must already be limited to the pages
    /// in the update.
    func fixPage(page: Pages, with rules: [Rule]) -> [Int] {
        var pages = page.pages

        while !isValid(page: pages, rules: rules) {
            for rule in rules {
                guard let index1 = pages.firstIndex(of: rule.first),
                      let index2 = pages.firstIndex(of: rule.second),
                      index2 < index1 else { continue }
                pages.swapAt(index1, index2)
            }
        }

        return pages
    }

    /// Whether every rule has its first page before its second page.
    func isValid(page: [Int], rules: [Rule]) -> Bool {
        rules.allSatisfy { rule in
            guard let index1 = page.firstIndex(of: rule.first),
                  let index2 = page.firstIndex(of: rule.second) else { return true }
            return index1 < index2
        }
    }

    /// Reads the rules (before the blank line) and the updates (after it).
    func parse(_ input: [String]) -> ([Rule], [Pages]) {
        var rules = [Rule]()
        var pages = [Pages]()
        var foundPages = false

        for line in input {
            if line.isEmpty {
                foundPages = true
                continue
            }

            if foundPages {
                pages.append(Pages(pages: line.split(separator: ",").compactMap { Int($0) }))
            } else {
                let components = line.split(separator: "|").compactMap { Int($0) }
                guard components.count == 2 else { continue }
                rules.append(Rule(first: components[0], second: components[1]))
            }
        }

        return (rules, pages)
    }
}
