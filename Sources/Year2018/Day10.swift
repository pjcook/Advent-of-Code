import Foundation
import StandardLibraries

/// Day 10: The Stars Align
///
/// Points drift with constant velocity. The message appears when the points are at their most
/// compact, which is when the height of their bounding box is smallest.
public class Day10 {
    public init() {}

    public let regex = try! RegularExpression(pattern: #"position=<\s?([-\d]*),\s{0,2}([-\d]*)>\svelocity=<\s?([-\d]*),\s{0,2}([-\d]*)>"#)

    /// The message the stars spell out, read using the puzzle's 6x10 letter font.
    /// Unrecognised glyphs are returned as `?`.
    public func part1(_ input: [String]) -> String {
        readMessage(solve(input).picture)
    }

    /// The number of seconds taken for the message to appear.
    public func part2(_ input: [String]) -> Int {
        solve(input).seconds
    }

    /// Finds the moment the stars are most compact and draws them, one string per row using `#` and `.`.
    public func solve(_ input: [String]) -> (picture: [String], seconds: Int) {
        let data = parse(input)
        var seconds = 0
        var height = bounds(of: positions(of: data, at: 0)).height
        // Bounding-box height is convex in time, so stop at the first time it grows.
        while true {
            let nextHeight = bounds(of: positions(of: data, at: seconds + 1)).height
            if nextHeight >= height { break }
            height = nextHeight
            seconds += 1
        }
        return (draw(positions(of: data, at: seconds)), seconds)
    }

    public func parse(_ input: [String]) -> [DataItem] {
        var data = [DataItem]()

        for line in input {
            let match = try! regex.match(line)
            if match.captureGroups.count == 4 {
                let p1 = try! match.integer(at: 0)
                let p2 = try! match.integer(at: 1)
                let p3 = try! match.integer(at: 2)
                let p4 = try! match.integer(at: 3)
                data.append(DataItem(position: Point(x: p1, y: p2), velocity: Point(x: p3, y: p4)))
            }
        }

        return data
    }

    /// Draws the points as rows of `#` (star) and `.` (empty), cropped to their bounding box.
    public func draw(_ points: [Point]) -> [String] {
        let box = bounds(of: points)
        let stars = Set(points)
        return (box.minY...box.maxY).map { y in
            String((box.minX...box.maxX).map { x in stars.contains(Point(x: x, y: y)) ? "#" : "." })
        }
    }

    /// Converts a picture of letters in the 6x10 font into text.
    public func readMessage(_ picture: [String]) -> String {
        guard picture.count == Day10Font.glyphHeight, let width = picture.first?.count else { return "" }
        let rows = picture.map(Array.init)
        return stride(from: 0, to: width, by: Day10Font.glyphPitch).map { start in
            let glyph = rows.map { String($0[start..<min(start + Day10Font.glyphWidth, width)]) }
            return Day10Font.letter(for: glyph).map(String.init) ?? "?"
        }.joined()
    }

    private func positions(of data: [DataItem], at seconds: Int) -> [Point] {
        data.map { $0.position + $0.velocity * seconds }
    }

    private func bounds(of points: [Point]) -> (minX: Int, maxX: Int, minY: Int, maxY: Int, height: Int) {
        let xs = points.map(\.x)
        let ys = points.map(\.y)
        let minY = ys.min() ?? 0
        let maxY = ys.max() ?? 0
        return (xs.min() ?? 0, xs.max() ?? 0, minY, maxY, maxY - minY)
    }

    public struct DataItem {
        public let position: Point
        public let velocity: Point

        public init(position: Point, velocity: Point) {
            self.position = position
            self.velocity = velocity
        }
    }
}
