public extension Direction {
    /// Creates a direction from the arrow-style characters used in puzzle inputs.
    ///
    /// Both the caret style (`^ v < >`) and the letter style (`U D L R`) are accepted.
    /// Any other character returns `nil`, so callers can skip stray characters such as newlines.
    ///
    /// ```swift
    /// Direction(arrow: "^")   // .up
    /// Direction(arrow: "R")   // .right
    /// Direction(arrow: "x")   // nil
    /// ```
    init?(arrow: Character) {
        switch arrow {
        case "^", "U": self = .up
        case "v", "D": self = .down
        case "<", "L": self = .left
        case ">", "R": self = .right
        default: return nil
        }
    }
}

public extension Point {
    /// The point one step away in `direction`, where `up` is `-y`.
    func moved(_ direction: Direction) -> Point {
        self + direction.point
    }
}
