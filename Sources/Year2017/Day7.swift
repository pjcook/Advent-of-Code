/// Day 7: Recursive Circus.
///
/// The input describes a tower of programs. Each program has a weight and may hold up other
/// programs, which themselves may hold more, forming a tree. Part 1 finds the bottom (root) of the
/// tree, and part 2 finds the one program that has the wrong weight, which makes its tower
/// unbalanced.
public struct Day7 {
    public init() {}

    /// Part 1: the name of the program at the bottom of the tower.
    ///
    /// Every program except the root is held up by exactly one other, so the root is the only
    /// program that never appears in anybody's list of children.
    public func part1(_ input: [String]) -> String {
        let listings = parse(input)
        let held = Set(listings.flatMap(\.children))
        return listings.first { !held.contains($0.id) }?.id ?? ""
    }

    /// Part 2: the weight the single wrongly weighted program should have to balance the tower.
    ///
    /// - Parameter rootID: The program at the bottom of the tower, as found by ``part1(_:)``.
    public func part2(_ input: [String], rootID: String) -> Int {
        let listings = Dictionary(uniqueKeysWithValues: parse(input).map { ($0.id, $0) })
        return correctedWeight(of: rootID, in: listings) ?? 0
    }

    /// One line of the input: a program, its own weight and the programs it holds up.
    struct Listing {
        let id: String
        let weight: Int
        let children: [String]
    }

    /// The corrected weight of the unbalanced program at or below `id`, if there is one.
    ///
    /// The wrong program is the deepest one whose siblings disagree with it, since a mistake low
    /// down makes every tower above it look unbalanced too. So the children are searched first;
    /// only when all of them are fine is this program's own set of children examined. If one child
    /// tower weighs differently from the others, its weight is adjusted by the difference.
    private func correctedWeight(of id: String, in listings: [String: Listing]) -> Int? {
        guard let listing = listings[id] else { return nil }

        for child in listing.children {
            if let corrected = correctedWeight(of: child, in: listings) {
                return corrected
            }
        }

        let towers = listing.children.compactMap { child in
            listings[child].map { (listing: $0, total: totalWeight(of: child, in: listings)) }
        }
        let counts = Dictionary(towers.map { ($0.total, 1) }, uniquingKeysWith: +)
        guard let odd = towers.first(where: { counts[$0.total] == 1 }),
              let expected = towers.first(where: { counts[$0.total, default: 0] > 1 })?.total
        else { return nil }

        return odd.listing.weight + (expected - odd.total)
    }

    /// The weight of a program plus everything it holds up.
    private func totalWeight(of id: String, in listings: [String: Listing]) -> Int {
        guard let listing = listings[id] else { return 0 }
        return listing.children.reduce(listing.weight) { $0 + totalWeight(of: $1, in: listings) }
    }
}

extension Day7 {
    /// Reads lines such as `fwft (72) -> ktlj, cntj, xhth`. The `->` and the children are only
    /// present for programs that hold others up.
    func parse(_ input: [String]) -> [Listing] {
        input.compactMap { line in
            let parts = line
                .replacing(" -> ", with: " ")
                .replacing("(", with: "")
                .replacing(")", with: "")
                .replacing(",", with: "")
                .split(separator: " ")
                .map(String.init)
            guard parts.count >= 2, let weight = Int(parts[1]) else { return nil }
            return Listing(id: parts[0], weight: weight, children: Array(parts[2...]))
        }
    }
}
