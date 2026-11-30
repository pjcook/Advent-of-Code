import Foundation

/// Walks around the outer edge of an area of tiles and returns the tiles that touch that edge.
///
/// The walk keeps the area on one side and turns whenever it can't go straight on, stopping when it is back at
/// the starting tile facing the starting direction. A tile is included each time the walk stands on it.
///
/// - Parameters:
///   - point: The tile to start from. It should be on the edge of `tiles`.
///   - initialDirection: The direction to start walking in. The empty space should be on the side given by
///     ``Direction/emptyEdge`` of this direction (that is, to the left when walking `.up`).
///   - tiles: Every tile that makes up the area.
///   - changedDirection: Called every time the walk turns, which is a convenient way to count the sides of the
///     area.
/// - Returns: The tiles touched by the walk.
///
/// ```swift
/// // A 2×2 square of tiles: walking right along the top edge finds all four tiles
/// // and turns four times.
/// let square: [Point] = [Point(0, 0), Point(1, 0), Point(0, 1), Point(1, 1)]
/// var turns = 0
/// let edge = followEdge(from: Point(0, 0), with: .right, tiles: square) { turns += 1 }
/// edge.count   // 4
/// ```
public func followEdge(from point: Point, with initialDirection: Direction, tiles: [Point], changedDirection: (() -> Void)?) -> Set<Point> {
    var position = point
    var direction: Direction = initialDirection
    var edges = Set<Point>()
    while true {
        edges.insert(position)
        if canContinue(from: position, in: direction, plots: tiles) {
            position = position + direction.point

            // Exit when back at start
            if position == point, direction == initialDirection {
                break
            }
            continue
        }

        changedDirection?()
        changeDirection(from: &position, in: &direction, plots: tiles)

        // Exit when back at start
        if position == point, direction == initialDirection {
            break
        }
    }

    return edges
}

private func canContinue(from point: Point, in direction: Direction, plots: [Point]) -> Bool {
    let next = point + direction.point
    return plots.contains(next) && !plots.contains(next + direction.emptyEdge.point)
}

private func changeDirection(from point: inout Point, in direction: inout Direction, plots: [Point]) {
    let next = point + direction.point

    if plots.contains(next + direction.emptyEdge.point) {
        point = next + direction.emptyEdge.point
        direction = direction.emptyEdge
    } else {
        direction = direction.emptyEdge.opposite
    }
}
