import Foundation

public extension Collection where Element: Comparable {
    /// The smallest and largest elements in a single pass, as `(min, max)`.
    ///
    /// Traps if the collection is empty.
    ///
    /// ```swift
    /// [3, 9, 1, 4].extremes()   // (1, 9)
    /// ```
    func extremes() -> (Element, Element) {
        var minElement = self[startIndex]
        var maxElement = self[startIndex]

        for element in dropFirst() {
            minElement = Swift.min(minElement, element)
            maxElement = Swift.max(maxElement, element)
        }

        return (minElement, maxElement)
    }
}

public extension Collection where Element == Point {
    /// The smallest and largest `x` and `y` values as a pair of corner points, `(min, max)`.
    ///
    /// - Important: The search starts from `(0, 0)`, so the origin always counts as part of the
    ///   result. The minimum corner is never above or to the right of zero and the maximum is never
    ///   below or to the left of it. Use `minMax()` if you need the true bounds of points
    ///   that may all lie on one side of the origin.
    ///
    /// ```swift
    /// [Point(2, 3), Point(5, 1)].extremes()    // (Point(0, 0), Point(5, 3))
    /// [Point(-2, 1), Point(4, -3)].extremes()  // (Point(-2, -3), Point(4, 1))
    /// ```
    func extremes() -> (Point, Point) {
        var minX = 0
        var minY = 0
        var maxX = 0
        var maxY = 0

        for element in self {
            minX = Swift.min(minX, element.x)
            minY = Swift.min(minY, element.y)
            maxX = Swift.max(maxX, element.x)
            maxY = Swift.max(maxY, element.y)
        }

        return (Point(minX, minY), Point(maxX, maxY))
    }
}

public extension Collection where Self.Iterator.Element: Collection {
    /// Swaps the rows and columns of a rectangular collection of collections.
    ///
    /// The width is taken from the first row, so every row must be at least that long.
    /// An empty collection gives an empty array.
    ///
    /// ```swift
    /// [[1, 2, 3],
    ///  [4, 5, 6]].transpose   // [[1, 4], [2, 5], [3, 6]]
    /// ```
    var transpose: Array<Array<Self.Iterator.Element.Iterator.Element>> {
        guard let firstRow = first else { return [] }
        return firstRow.indices.map { index in
            map { $0[index] }
        }
    }
}

/// Transformations for a grid of text where each string is one row.
///
/// `rotateLeft()` assumes the grid is square; the flips work on any shape.
public extension Array where Element == String {
    /// Reverses every row (a mirror image left to right).
    ///
    /// ```swift
    /// ["ab", "cd"].flipHorizontal()   // ["ba", "dc"]
    /// ```
    func flipHorizontal() -> [String] {
        map { String($0.reversed()) }
    }

    /// Reverses the order of the rows (a mirror image top to bottom).
    ///
    /// ```swift
    /// ["ab", "cd"].flipVertical()   // ["cd", "ab"]
    /// ```
    func flipVertical() -> [String] {
        Array(reversed())
    }

    /// Flips both horizontally and vertically, which is the same as rotating by 180 degrees.
    ///
    /// ```swift
    /// ["ab", "cd"].flipHorizontalAndVertical()   // ["dc", "ba"]
    /// ```
    func flipHorizontalAndVertical() -> [String] {
        return flipHorizontal().flipVertical()
    }

    /// Rotates a square grid a quarter turn counter-clockwise.
    ///
    /// ```swift
    /// ["ab",
    ///  "cd"].rotateLeft()   // ["bd",
    ///                       //  "ac"]
    /// ```
    func rotateLeft() -> [String] {
        var results = [String]()

        for y in (0..<self.count).reversed() {
            var row = ""
            for x in 0..<self[y].count {
                row.append(String((self[x])[y]))
            }
            results.append(row)
        }

        return results
    }
}
