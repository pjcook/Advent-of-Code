import StandardLibraries

extension Day12 {
    /// One of the four doorways of a room, each in the middle of its side.
    enum Door: Int, CaseIterable {
        case left, up, down, right

        /// The doorway of the neighbouring room that this doorway opens onto.
        var facing: Door {
            switch self {
            case .left: .right
            case .right: .left
            case .up: .down
            case .down: .up
            }
        }

        /// The position of the room (or cell) on the other side of this doorway.
        func neighbour(of point: Point) -> Point {
            switch self {
            case .left: point.left()
            case .right: point.right()
            case .up: point.up()
            case .down: point.down()
            }
        }

        /// The position of this doorway on the outside of a square grid.
        func position(inGridOfSize size: Int) -> Point {
            let centre = size / 2
            return switch self {
            case .left: Point(0, centre)
            case .right: Point(size - 1, centre)
            case .up: Point(centre, 0)
            case .down: Point(centre, size - 1)
            }
        }
    }
}
