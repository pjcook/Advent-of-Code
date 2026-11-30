/// Day 7: No Space Left On Device.
///
/// The input is a terminal session of `cd` and `ls` commands that reveals a directory tree. The
/// session is replayed to rebuild the tree, with each directory's size being the total size of
/// everything beneath it. Part 1 sums the sizes of all small directories; part 2 finds the
/// smallest directory whose deletion frees enough space for an update.
public struct Day7 {
    public init() {}

    /// Part 1: the sum of the sizes of every directory of at most 100,000.
    public func part1(_ input: [String]) -> Int {
        allDirectories(in: parse(input))
            .map(\.size)
            .filter { $0 <= 100_000 }
            .reduce(0, +)
    }

    /// Part 2: the size of the smallest directory that, once deleted, leaves at least
    /// `requiredFreeSpace` free on the file system.
    ///
    /// The space still to free is the requirement minus what is already free. If no directory
    /// is large enough the whole tree (the root) is the answer.
    public func part2(_ input: [String], requiredFreeSpace: Int = 30_000_000, fileSystemSize: Int = 70_000_000) -> Int {
        let root = parse(input)
        let additionalSpaceNeeded = requiredFreeSpace - (fileSystemSize - root.size)
        return allDirectories(in: root)
            .map(\.size)
            .filter { $0 > additionalSpaceNeeded }
            .min() ?? root.size
    }

    /// `root` and every directory beneath it.
    private func allDirectories(in root: Dir) -> [Dir] {
        let children = root.contents.compactMap { $0 as? Dir }
        return [root] + children.flatMap(allDirectories)
    }
}

/// Something in the file system: a file or a directory.
public protocol FolderItem {
    var name: String { get }
    var size: Int { get }
}

extension Day7 {
    /// A file with a fixed size.
    public struct File: FolderItem {
        public let name: String
        public let size: Int

        public init(name: String, size: Int) {
            self.name = name
            self.size = size
        }
    }

    /// A directory whose size is the total size of its contents, calculated once on first use
    /// (the tree is fully built before any size is read).
    public final class Dir: FolderItem {
        public let name: String
        public let parent: Dir?
        public var contents: [FolderItem]

        private var calculatedSize: Int?
        public var size: Int {
            if let calculatedSize {
                return calculatedSize
            }
            let total = contents.reduce(0) { $0 + $1.size }
            calculatedSize = total
            return total
        }

        public init(name: String, parent: Dir?, contents: [FolderItem]) {
            self.name = name
            self.parent = parent
            self.contents = contents
        }
    }

    /// Replays the terminal session to rebuild the directory tree and returns its root.
    ///
    /// `cd /` and `cd ..` move around the tree, `cd name` enters a child (creating it if `ls`
    /// has not listed it), `dir name` lines add a subdirectory and `size name` lines add a file.
    /// `ls` itself needs no action because its output is handled line by line.
    public func parse(_ input: [String]) -> Dir {
        let root = Dir(name: "/", parent: nil, contents: [])
        var current = root

        for line in input {
            let components = line.split(separator: " ").map(String.init)
            guard components.count >= 2 else { continue }

            switch components[0] {
            case "$":
                guard components[1] == "cd", components.count >= 3 else { break }
                switch components[2] {
                case "/":
                    current = root
                case "..":
                    current = current.parent ?? current
                default:
                    if let child = current.contents.first(where: { $0.name == components[2] }) as? Dir {
                        current = child
                    } else {
                        let child = Dir(name: components[2], parent: current, contents: [])
                        current.contents.append(child)
                        current = child
                    }
                }
            case "dir":
                current.contents.append(Dir(name: components[1], parent: current, contents: []))
            default:
                current.contents.append(File(name: components[1], size: Int(components[0]) ?? 0))
            }
        }

        return root
    }
}
