import StandardLibraries

extension Day12 {
    /// A type of room, as described in the puzzle input.
    struct Room {
        /// The case sensitive, single-character name other rooms use to refer to this one.
        let id: Character

        /// The room deployed in recursive mode: a square grid where each cell names the room to
        /// deploy at that position.
        let recursiveGrid: Grid<String>

        /// The room deployed in mundane mode: a square grid of walls (`#`) and floor (`.`), with a
        /// single doorway in the middle of each side.
        let mundaneGrid: Grid<String>
    }
}
