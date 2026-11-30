import Foundation
import StandardLibraries

/// Day 13: Distress Signal.
///
/// Each packet is a nested list of integers, such as `[1,[2,[3]],4]`. Packets are compared
/// element by element: two integers compare numerically, two lists compare recursively (and the
/// shorter list is smaller if all else is equal), and when an integer meets a list the integer
/// is wrapped in a list first. Part 1 sums the 1-based indices of the pairs already in the right
/// order. Part 2 sorts all packets together with two divider packets and multiplies the
/// dividers' positions.
public struct Day13 {
    public init() {}

    /// Part 1: the sum of the 1-based indices of the pairs of packets in the right order.
    public func part1(_ input: [String]) throws -> Int {
        var total = 0

        for (index, pair) in input.split(separator: "").enumerated() {
            guard let first = pair.first, let last = pair.last else { continue }
            if process(list1: try parse(first), list2: try parse(last)) == .rightOrder {
                total += index + 1
            }
        }

        return total
    }

    /// Part 2: the product of the positions of the divider packets `[[2]]` and `[[6]]` once every
    /// packet (plus the dividers) is sorted.
    ///
    /// A divider's position is one more than the number of packets that sort before it, so
    /// there is no need to actually sort. `[[2]]` sorts before `[[6]]`, so it also adds one to
    /// the position of the second divider.
    public func part2(_ input: [String]) throws -> Int {
        let packets = try input.filter { !$0.isEmpty }.map { try parse($0) }
        let divider1: [Any] = [[2]]
        let divider2: [Any] = [[6]]

        let before1 = packets.count { process(list1: $0, list2: divider1) == .rightOrder }
        let before2 = packets.count { process(list1: $0, list2: divider2) == .rightOrder }

        return (before1 + 1) * (before2 + 2)
    }

    /// Compares two packets: whether they are in the right order, the wrong order or equal.
    public func process(list1: [Any], list2: [Any]) -> CompareResult {
        for (item1, item2) in zip(list1, list2) {
            let result = compare(item1, item2)
            if result != .sameOrder { return result }
        }

        if list1.count < list2.count { return .rightOrder }
        if list1.count > list2.count { return .wrongOrder }
        return .sameOrder
    }

    /// Compares two packet elements, each of which is an integer or a list.
    private func compare(_ item1: Any, _ item2: Any) -> CompareResult {
        switch (item1, item2) {
        case let (number1 as Int, number2 as Int):
            if number1 < number2 { return .rightOrder }
            if number1 > number2 { return .wrongOrder }
            return .sameOrder
        case let (list1 as [Any], list2 as [Any]):
            return process(list1: list1, list2: list2)
        case let (number1 as Int, list2 as [Any]):
            return process(list1: [number1], list2: list2)
        case let (list1 as [Any], number2 as Int):
            return process(list1: list1, list2: [number2])
        default:
            return .sameOrder
        }
    }

    /// Parses a packet such as `[1,[2,3]]` as JSON, giving nested `[Any]` arrays of `Int`.
    public func parse<S: StringProtocol>(_ line: S) throws -> [Any] {
        guard let data = line.data(using: .utf8),
              let packet = try JSONSerialization.jsonObject(with: data, options: .fragmentsAllowed) as? [Any]
        else { throw RegularExpression.NoMatch(input: String(line)) }
        return packet
    }

    /// The result of comparing two packets.
    public enum CompareResult {
        case rightOrder
        case wrongOrder
        case sameOrder
    }
}
