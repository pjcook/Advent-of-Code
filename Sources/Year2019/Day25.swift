import StandardLibraries

/// A command that can be typed into the text adventure.
public enum Action {
    public enum Movement: String {
        case north, south, east, west
    }

    case move(Movement)
    case take(String)
    case drop(String)
    case inventory

    /// The line of text the game expects, including the newline that ends it.
    var command: String {
        let text = switch self {
        case let .move(movement): movement.rawValue
        case let .take(name): "take \(name)"
        case let .drop(name): "drop \(name)"
        case .inventory: "inv"
        }
        return text + "\n"
    }
}

/// Day 25: Cryostasis.
///
/// The Intcode program is a text adventure in which Santa's ship must be explored by typing
/// commands: move in a compass direction, take or drop an item. Some items are dangerous to
/// pick up, and a security checkpoint compares your inventory's weight to a limit. The answer
/// is the code printed once the right combination of items gets you into the airlock.
///
/// The game was explored by hand once. `route` is that walk: collect the four safe items that
/// are heavy enough to pass the checkpoint, then step onto the pressure-sensitive floor. The
/// program is then simply run with that text typed in, and the code is read from its output.
public struct Day25 {
    public init() {}

    /// The commands that collect the right items and enter the airlock.
    public static let route: [Action] = [
        .move(.north), .take("sand"),
        .move(.north), .move(.north), .take("astrolabe"),
        .move(.south), .move(.south), .move(.south),
        .move(.west), .move(.north), .take("shell"),
        .move(.south), .move(.south),
        .move(.west), .take("ornament"),
        .move(.west), .move(.south), .move(.south)
    ]

    /// Plays `route` and returns the airlock code the game prints at the end.
    ///
    /// The game's output is text, so every output value is turned back into a character and the
    /// number after "by typing" in the closing message is the code. Returns `-1` if no code is
    /// found.
    public func part1(_ input: [Int]) -> Int {
        let commands = Self.route.flatMap { $0.command.toAscii() }
        let transcript = IntcodeRunner(program: input)
            .run(inputs: commands)
            .compactMap { $0.toAscii() }
            .joined()

        guard let range = transcript.firstRange(of: "by typing ") else { return -1 }
        return Int(transcript[range.upperBound...].prefix(while: \.isNumber)) ?? -1
    }
}
