import Foundation
import StandardLibraries

/// Day 10: Monitoring Station.
///
/// An asteroid map shows where asteroids (`#`) sit. A station on one asteroid can see another
/// only if no third asteroid lies exactly in between, so each *direction* from the station shows
/// at most one asteroid: the nearest. Part 1 finds the asteroid that sees the most directions.
/// Part 2 sweeps a laser clockwise from straight up, vaporizing the nearest asteroid in each
/// direction per rotation.
///
/// Directions are compared exactly by reducing the offset `(dx, dy)` by its greatest common
/// divisor: two asteroids are on the same line of sight precisely when they reduce to the same
/// vector. That avoids comparing floating-point angles for equality.

/// The positions of every `#` in the map rows.
public func readAsteroidMap(_ input: [[String]]) -> [Point] {
    var asteroidPoints = [Point]()
    for (y, row) in input.enumerated() {
        for (x, cell) in row.enumerated() where cell == "#" {
            asteroidPoints.append(Point(x: x, y: y))
        }
    }
    return asteroidPoints
}

/// The offset from `origin` to `target` reduced to its smallest whole-number step.
///
/// Every point on the same ray from `origin` reduces to the same value, e.g. `(2, 4)` and `(3, 6)`
/// both give `(1, 2)`.
private func direction(from origin: Point, to target: Point) -> Point {
    let offset = target - origin
    let divisor = greatestCommonDivisor(offset.x, offset.y)
    return Point(x: offset.x / divisor, y: offset.y / divisor)
}

/// Part 1: the asteroid that can see the most others, and how many it sees.
///
/// For each candidate, the number of distinct reduced directions to all other asteroids is the
/// number of asteroids it can detect (the rest are hidden behind a nearer one). Ties keep the
/// first asteroid in reading order.
///
/// - Returns: The number of visible asteroids and the position of the best base.
public func calculateBestAsteroidBaseCount(_ asteroidPoints: [Point]) -> (Int, Point) {
    var bestAsteroid = Point.zero
    var bestCount = 0

    for asteroid in asteroidPoints {
        let visible = Set(asteroidPoints.filter { $0 != asteroid }.map { direction(from: asteroid, to: $0) })
        if visible.count > bestCount {
            bestCount = visible.count
            bestAsteroid = asteroid
        }
    }

    return (bestCount, bestAsteroid)
}

/// Part 2: the asteroids in the order the station's laser vaporizes them.
///
/// The laser starts pointing up and rotates clockwise, destroying one asteroid per direction
/// each time it passes. The asteroids are grouped by direction (nearest first within a group) and
/// the groups are ordered by clockwise angle from up. Each sweep takes the nearest remaining
/// asteroid from every group in turn, until all are gone. Asteroids hidden behind others
/// therefore go in a later rotation.
///
/// - Parameters:
///   - asteroidPoints: Every asteroid on the map, including the station's.
///   - stationCoords: The asteroid the station is built on.
///   - mapSize: The size of the map (not needed for the calculation).
public func vaporizeAsteroids(_ asteroidPoints: [Point], stationCoords: Point, mapSize: CGSize) -> [Point] {
    let groups = Dictionary(grouping: asteroidPoints.filter { $0 != stationCoords }) {
        direction(from: stationCoords, to: $0)
    }

    // Nearest asteroid last, so `popLast` takes the nearest first.
    var queues = groups
        .map { direction, points in
            (
                angle: stationCoords.angle(to: stationCoords + direction),
                points: points.sorted { stationCoords.manhattanDistance(to: $0) > stationCoords.manhattanDistance(to: $1) }
            )
        }
        .sorted { $0.angle < $1.angle }

    let total = groups.values.reduce(0) { $0 + $1.count }
    var vaporized = [Point]()
    while vaporized.count < total {
        for index in queues.indices {
            if let nearest = queues[index].points.popLast() {
                vaporized.append(nearest)
            }
        }
    }

    return vaporized
}
