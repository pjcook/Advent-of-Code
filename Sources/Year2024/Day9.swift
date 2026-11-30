import StandardLibraries

/// Day 9: Disk Fragmenter.
///
/// The input is a disk map: alternating lengths of file blocks and free space, where files are
/// numbered by their order. Part 1 compacts the disk by moving single blocks from the end into the
/// leftmost gaps. Part 2 moves whole files instead, each once, in decreasing ID order, into the
/// leftmost gap that is big enough. The answer is the checksum: the sum of block position times
/// file ID.
public struct Day9 {
    public init() {}

    /// A file on the disk: its ID, first block and length.
    private struct File {
        let id: Int
        var start: Int
        let length: Int
    }

    /// A run of free blocks.
    private struct Gap {
        var start: Int
        var length: Int
    }

    /// Part 1: the checksum after moving file blocks one at a time into the leftmost free block.
    ///
    /// Two indices close in on each other: the left one finds the next free block and the right
    /// one the last file block, which is moved into it. Free blocks at the end are skipped.
    public func part1(_ input: String) -> Int {
        var disk = blocks(of: input)
        var left = 0
        var right = disk.count - 1

        while left < right {
            if disk[left] != nil {
                left += 1
            } else if disk[right] == nil {
                right -= 1
            } else {
                disk.swapAt(left, right)
            }
        }

        return disk.enumerated().reduce(0) { $0 + $1.offset * ($1.element ?? 0) }
    }

    /// Part 2: the checksum after moving whole files into the leftmost gap that fits.
    ///
    /// Files are tried once each from the highest ID down. A file only moves to a gap that starts
    /// before it, and the gap shrinks from its left edge by the file's length. The checksum of a
    /// file of `n` blocks starting at `s` is `id * (s + (s+1) + ... + (s+n-1))`.
    public func part2(_ input: String) -> Int {
        var (files, gaps) = layout(of: input)

        for fileIndex in files.indices.reversed() {
            let file = files[fileIndex]
            guard let gapIndex = gaps.firstIndex(where: { $0.length >= file.length && $0.start < file.start }) else {
                continue
            }

            files[fileIndex].start = gaps[gapIndex].start
            gaps[gapIndex].start += file.length
            gaps[gapIndex].length -= file.length
        }

        return files.reduce(0) { total, file in
            let positionSum = file.length * (2 * file.start + file.length - 1) / 2
            return total + file.id * positionSum
        }
    }

    /// The digits of the disk map.
    private func digits(of input: String) -> [Int] {
        input.compactMap(\.wholeNumberValue)
    }

    /// The disk as one entry per block: the file ID, or `nil` for free space.
    private func blocks(of input: String) -> [Int?] {
        var disk = [Int?]()

        for (index, length) in digits(of: input).enumerated() {
            let id: Int? = index.isMultiple(of: 2) ? index / 2 : nil
            disk.append(contentsOf: repeatElement(id, count: length))
        }

        return disk
    }

    /// The files and the gaps between them, in disk order.
    private func layout(of input: String) -> ([File], [Gap]) {
        var files = [File]()
        var gaps = [Gap]()
        var position = 0

        for (index, length) in digits(of: input).enumerated() {
            if index.isMultiple(of: 2) {
                files.append(File(id: index / 2, start: position, length: length))
            } else if length > 0 {
                gaps.append(Gap(start: position, length: length))
            }
            position += length
        }

        return (files, gaps)
    }
}
