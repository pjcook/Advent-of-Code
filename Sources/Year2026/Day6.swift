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
//        let trios: [Node] = nodes.values.filter { $0.neighbours.count == 3 }
        let side = Int(Double(nodes.values.count).squareRoot())
        let centre = Point(side / 2, side / 2)
        start.coordinate = .zero

        print(start.id, side, centre)

        var current = start.id
        var finalNode = start
//        var seen = Set([current])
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

    func display(_ nodes: [Node]) {
        for node in nodes {
            print(node.id, node.neighbours)
        }
    }

    /// Part 2: not yet solved.
    public func part2(_ input: [String]) -> Int {
        0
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
