import StandardLibraries

/// Day 6 of Advent of Code 2026.
///
/// Awaiting a solution: this is a placeholder template and both parts currently return `0`.
public struct Day6 {
    public init() {}

    final class Node {
        let id: Int
        var coordinate: Point?
        var neighbours: Set<Int>

        init(id: Int, coordinate: Point? = nil, neighbours: Set<Int>) {
            self.id = id
            self.coordinate = coordinate
            self.neighbours = neighbours
        }
    }

    /// Find the light in the exact centre of the grid
    public func part1(_ input: [String]) -> Int {
        let nodes = parse(input)

        // Find first edge
        // Pick any node that only has 2 neighbours, this is a corner.
        // Traverse a row until you get to the centre of the row, fill in coordinates, and also fill in coordinates to the node below.
        let start = nodes.values.first { $0.neighbours.count == 2 }!
        let side = Int(Double(nodes.values.count).squareRoot())
        let centre = Point(side / 2, side / 2)
        start.coordinate = .zero

        var current = start.id
        var finalNode = start
        var cache: [Point:Node] = [.zero: start]
        let trios = nodes.values.filter { $0.neighbours.count == 3 }

        // build first half line
        for i in 1...centre.x {
            let point = Point(i, 0)
            let node = trios.first { $0.coordinate == nil && $0.neighbours.contains(current) }!
            node.coordinate = point
            cache[point] = node
            current = node.id
        }

        let quads = nodes.values.filter { $0.neighbours.count == 4 }
        for y in 1...centre.y {
            // sort out the first item on the row
            let point = Point(0, y)
            current = cache[Point(0,y-1)]!.id
            let node = trios.first { $0.coordinate == nil && $0.neighbours.contains(current) }!
            node.coordinate = point
            cache[point] = node
            current = node.id

            for x in 1...centre.x {
                let point = Point(x,y)
                let topID = cache[Point(x,y-1)]!.id
                let leftID = cache[Point(x-1,y)]!.id
                let node = quads.first { $0.coordinate == nil && $0.neighbours.isSuperset(of: Set([topID,leftID])) }!
                node.coordinate = point
                current = node.id
                finalNode = node
                cache[point] = node
            }
        }

        return finalNode.id
    }

    /// The light with ID 1 goes at coordinates 47,30.
    /// The light with ID 2 goes at coordinates 29,59.
    /// The light with ID 3 goes at coordinates 56,35.
    /// -> what are the coordinates of the light with ID 2026
    public func part2(_ input: [String], pointWithID: Int, p1: Point, p2: Point, p3: Point) -> Point {
        let nodes = parse(input)

        // Need to orient the grid so it's rotated or flipped to the correct axis
        let corners = nodes.values.filter { $0.neighbours.count == 2 }
        for corner in corners {
            for right in corner.neighbours {
                calculateCoordinates(nodes: nodes, start: corner, firstRight: right)
                let moveBy = p1 - nodes[1]!.coordinate!
                if p2 - nodes[2]!.coordinate! == moveBy,
                p3 - nodes[3]!.coordinate! == moveBy {
                    return nodes[pointWithID]!.coordinate! + moveBy
                }
            }
        }

        return .zero
    }
}

extension Day6 {
    func calculateCoordinates(nodes: [Int:Node], start: Node, firstRight: Int) {
        // reset coordinates
        for node in nodes.values {
            node.coordinate = nil
        }

        // Find first edge
        // Pick any node that only has 2 neighbours, this is a corner.
        // Traverse a row until you get to the centre of the row, fill in coordinates, and also fill in coordinates to the node below.
        let side = Int(Double(nodes.values.count).squareRoot())
        start.coordinate = .zero

        var current = start.id
        var cache: [Point:Node] = [.zero: start]
        let trios = nodes.values.filter { $0.neighbours.count == 3 }

        // populate first right
        let rightPoint = Point(1, 0)
        let rightNode = nodes[firstRight]!
        rightNode.coordinate = rightPoint
        cache[rightPoint] = rightNode
        current = rightNode.id

        // build first line
        for i in 2..<side-1 {
            let point = Point(i, 0)
            let node = trios.first { $0.coordinate == nil && $0.neighbours.contains(current) }!
            node.coordinate = point
            cache[point] = node
            current = node.id
        }

        // deal with the end of the line
        let point = Point(side-1, 0)
        let node = nodes.values.first { $0.coordinate == nil &&
            $0.neighbours.count == 2 && $0.neighbours.contains(current) }!
        node.coordinate = point
        cache[point] = node
        current = node.id

        let quads = nodes.values.filter { $0.neighbours.count == 4 }
        for y in 1..<side-1 {
            // sort out the first item on the row
            let point = Point(0, y)
            current = cache[Point(0,y-1)]!.id
            let node = trios.first { $0.coordinate == nil && $0.neighbours.contains(current) }!
            node.coordinate = point
            cache[point] = node
            current = node.id

            for x in 1..<side-1 {
                let point = Point(x,y)
                let topID = cache[Point(x,y-1)]!.id
                let leftID = cache[Point(x-1,y)]!.id
                let node = quads.first { $0.coordinate == nil && $0.neighbours.isSuperset(of: Set([topID,leftID])) }!
                node.coordinate = point
                current = node.id
                cache[point] = node
            }

            // do the final item
            let lastPoint = Point(side-1, y)
            let topID = cache[Point(side-1,y-1)]!.id
            let leftID = cache[Point(side-2,y)]!.id
            let lastNode = trios.first { $0.coordinate == nil && $0.neighbours.isSuperset(of: Set([topID,leftID])) }!
            lastNode.coordinate = lastPoint
            current = lastNode.id
            cache[lastPoint] = lastNode
        }

        // sort out the first item on the row
        let point2 = Point(0, side-1)
        current = cache[Point(0,side-2)]!.id
        let node2 = nodes.values.first { $0.coordinate == nil && $0.neighbours.count == 2 && $0.neighbours.contains(current) }!
        node2.coordinate = point2
        cache[point2] = node2
        current = node2.id

        // build last line
        for i in 1..<side-1 {
            let point = Point(i, side-1)
            let node = trios.first { $0.coordinate == nil && $0.neighbours.contains(current) }!
            node.coordinate = point
            cache[point] = node
            current = node.id
        }

        // deal with the end of the line
        let lastPoint = Point(side-1, side-1)
        let lastNode = nodes.values.first { $0.coordinate == nil &&
            $0.neighbours.count == 2 && $0.neighbours.contains(current) }!
        lastNode.coordinate = lastPoint
        cache[lastPoint] = lastNode
        current = lastNode.id
    }
}

extension Day6 {
    struct Instruction {
        let a: Int
        let b: Int
        let additionalConnections: Set<Int>

        init(a: Int, b: Int, additionalConnections: Set<Int>) {
            self.a = a
            self.b = b
            self.additionalConnections = additionalConnections
        }

        init?(_ instruction: String) {
            let items = instruction.components(separatedBy: ",")
            let part1 = items[0].components(separatedBy: "-")
            guard let a = Int(part1[0]), let b = Int(part1[1]) else { return nil }
            self.a = a
            self.b = b
            self.additionalConnections = Set(items.dropFirst().compactMap {
                Int($0)
            })
        }
    }

    func parse(_ input: [String]) -> [Int:Node] {
        input
            .compactMap(Instruction.init)
            .reduce(into: [Int:Node]()) { nodes, instruction in
                let nodeA = nodes[instruction.a] ?? Node(
                    id: instruction.a,
                    neighbours: [instruction.b]
                )
                let nodeB = nodes[instruction.b] ?? Node(
                    id: instruction.b,
                    neighbours: [instruction.a]
                )
                nodeB.neighbours.insert(instruction.a)
                nodeA.neighbours.insert(instruction.b)
                nodeA.neighbours.formUnion(instruction.additionalConnections)
                nodes[instruction.a] = nodeA
                nodes[instruction.b] = nodeB

                for id in instruction.additionalConnections {
                    let node = nodes[id] ?? Node(
                        id: id,
                        neighbours: [instruction.a]
                    )
                    node.neighbours.formUnion(Set([instruction.a]))
                    nodes[id] = node
                }
            }
    }
}
