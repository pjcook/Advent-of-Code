import StandardLibraries

/// Day 2: Bathroom Security.
///
/// Each line of input is a series of `U`/`D`/`L`/`R` moves on a keypad, starting from the key
/// where the previous line ended; the key reached at the end of each line is one digit of the
/// code. A move that would leave the keypad (or land on a gap) is ignored. Both parts are the same
/// walk over a different keypad layout.
public struct Day2 {
    public init() {}

    /// Part 1: the code on a plain 3x3 keypad, starting at `5`.
    public func part1(_ input: [String]) -> String {
        code(for: input, keypad: ["123", "456", "789"], start: Point(1, 1))
    }

    /// Part 2: the code on the diamond-shaped keypad, starting at `5`.
    public func part2(_ input: [String]) -> String {
        let keypad = [
            "  1  ",
            " 234 ",
            "56789",
            " ABC ",
            "  D  "
        ]
        return code(for: input, keypad: keypad, start: Point(0, 2))
    }

    /// Walks each line of moves over `keypad` and collects the final key of every line.
    ///
    /// Spaces mark places with no key, so moving onto one (or off the edge) is simply refused.
    private func code(for input: [String], keypad: [String], start: Point) -> String {
        let keys = keypad.map(Array.init)
        var point = start
        var code = ""

        for line in input {
            for direction in line.compactMap(Direction.init(arrow:)) {
                let next = point.moved(direction)
                if keys.indices.contains(next.y),
                   keys[next.y].indices.contains(next.x),
                   keys[next.y][next.x] != " " {
                    point = next
                }
            }
            code.append(keys[point.y][point.x])
        }

        return code
    }
}
