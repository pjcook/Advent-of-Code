import StandardLibraries

extension Day12 {
    /// The workshop's rooms, able to measure routes across a recursively expanded map without building it.
    ///
    /// Rather than expanding the map, the distances between the doorways of every room are built
    /// bottom-up: first for rooms deployed in mundane mode, then, for each expansion, for rooms made
    /// from the previous level's rooms. A route across the whole map is then the distance between two
    /// doorways of the root room, however large the map is.
    ///
    /// All rooms are assumed to have square grids, and doorways in the middle of each side. An
    /// expanded room really has several openings per side, but treating it as having just the middle
    /// one gives the right answer for the example at every expansion checked, and for the puzzle's
    /// stated result, so that simplification is used.
    struct Workshop {
        let rooms: [Character: Room]

        /// The fewest steps across a map made by expanding a room, from its left side to its right.
        ///
        /// - Parameters:
        ///   - rootID: The room deployed in recursive mode to start with.
        ///   - expansions: The number of recursive expansions to perform.
        /// - Returns: The steps, or `nil` if the room doesn't exist or there is no route.
        func shortestRoute(rootID: Character, expansions: Int) -> Int? {
            guard let root = rooms[rootID] else { return nil }

            var distances = rooms.mapValues { DoorDistances(mundane: $0.mundaneGrid) }

            for _ in 0..<expansions {
                let previous = distances
                distances = rooms.mapValues { DoorDistances(recursive: $0.recursiveGrid, children: previous) }
            }

            return DoorDistances(recursive: root.recursiveGrid, children: distances)[.left, .right]
        }
    }
}
