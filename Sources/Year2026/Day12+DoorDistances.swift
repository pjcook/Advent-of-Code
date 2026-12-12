import StandardLibraries

extension Day12 {
    /// The fewest steps between every pair of a room's four doorways.
    ///
    /// A distance is `nil` when the doorways aren't connected. A room's distances can be built
    /// directly from its mundane grid, or from the distances of the rooms that make up its
    /// recursive grid, so a room expanded any number of times is summarised by just 16 numbers.
    struct DoorDistances {
        private var table = [Int?](repeating: nil, count: Door.allCases.count * Door.allCases.count)

        subscript(from: Door, to: Door) -> Int? {
            get { table[from.rawValue * Door.allCases.count + to.rawValue] }
            set { table[from.rawValue * Door.allCases.count + to.rawValue] = newValue }
        }

        /// The distances between the doorways of a room deployed in mundane mode.
        init(mundane grid: Grid<String>) {
            for from in Door.allCases {
                for to in Door.allCases {
                    if from == to {
                        self[from, to] = 0
                        continue
                    }

                    let steps = grid.dijkstra(
                        start: from.position(inGridOfSize: grid.columns),
                        end: to.position(inGridOfSize: grid.columns),
                        calculateScore: { _ in 1 },
                        canEnter: { grid[$0] != "#" }
                    )
                    self[from, to] = steps == -1 ? nil : steps
                }
            }
        }

        /// The distances between the outer doorways of a room made of the rooms in a recursive grid.
        ///
        /// The outer doorways are taken to be the doorways in the middle of each side of the grid.
        ///
        /// - Parameters:
        ///   - grid: The recursive grid, each cell naming the room deployed at that position.
        ///   - children: The distances for each named room, one level of expansion down.
        init(recursive grid: Grid<String>, children: [Character: DoorDistances]) {
            let size = grid.columns

            /// A doorway of one of the rooms in the grid.
            struct State: Hashable {
                let position: Point
                let door: Door
            }

            func neighbours(of state: State) -> [(state: State, cost: Int)] {
                var result = [(state: State, cost: Int)]()

                // Step out through the doorway into the facing doorway of the next room.
                let next = state.door.neighbour(of: state.position)
                if (0..<size).contains(next.x), (0..<size).contains(next.y) {
                    result.append((State(position: next, door: state.door.facing), 1))
                }

                // Cross the room to each of its other doorways.
                if let id = grid[state.position].first, let child = children[id] {
                    for door in Door.allCases where door != state.door {
                        if let steps = child[state.door, door] {
                            result.append((State(position: state.position, door: door), steps))
                        }
                    }
                }
                return result
            }

            /// The room, and its doorway, that forms each outer doorway of the whole grid.
            func outer(_ door: Door) -> State {
                State(position: door.position(inGridOfSize: size), door: door)
            }

            for from in Door.allCases {
                for to in Door.allCases {
                    if from == to {
                        self[from, to] = 0
                        continue
                    }

                    self[from, to] = AStarSearch.shortestDistance(
                        from: outer(from),
                        isGoal: { $0 == outer(to) },
                        neighbours: neighbours(of:)
                    )
                }
            }
        }
    }
}
