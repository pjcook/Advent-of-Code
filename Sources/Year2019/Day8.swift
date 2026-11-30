import Foundation

/// Day 8: Space Image Format.
///
/// The image is a long string of digits split into equally sized layers stacked front to back.
/// Digit 0 is black, 1 is white and 2 is transparent.

extension Array {
    /// Splits the array into consecutive chunks of `size` elements; the last may be shorter.
    func chunked(into size: Int) -> [[Element]] {
        stride(from: 0, to: count, by: size).map {
            Array(self[$0 ..< Swift.min($0 + size, count)])
        }
    }
}

/// Part 1: the checksum of the layer with the fewest zeros.
///
/// Splits the digits into layers of `width * height` pixels, finds the layer containing the fewest
/// `0` digits (a corruption check) and multiplies its count of `1` digits by its count of `2` digits.
public func decodeImageFindMultiplier(_ data: String, size: CGSize) -> Int {
    let layers = data.compactMap { Int(String($0)) }.chunked(into: Int(size.width * size.height))

    guard let selectedLayer = layers.min(by: { zeroCount($0) < zeroCount($1) }) else { return 0 }

    return selectedLayer.count { $0 == 1 } * selectedLayer.count { $0 == 2 }
}

/// Part 2: decodes the image by looking down through the layers, and prints it.
///
/// Each pixel takes the first non-transparent value found from the front layer backwards. The
/// result is printed as a block of white and black squares (the puzzle answer is the letters
/// that appear), and returned as one string per row.
@discardableResult
public func renderImage(_ data: String, size: CGSize) -> [String] {
    let width = Int(size.width)
    let layers = data.compactMap { Int(String($0)) }.chunked(into: width * Int(size.height))

    let pixels = (0..<(width * Int(size.height))).map { index in
        layers.lazy.map { $0[index] }.first { $0 != 2 } ?? 2
    }

    let rows = pixels.chunked(into: width).map { row in
        row.map { $0 == 1 ? "◻️" : "◼️" }.joined()
    }
    rows.forEach { print($0) }
    return rows
}

/// The number of `0` pixels in `layer`.
private func zeroCount(_ layer: [Int]) -> Int {
    layer.count { $0 == 0 }
}
