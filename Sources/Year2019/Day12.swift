import StandardLibraries

/// Day 12: The N-Body Problem.
///
/// Four moons pull on each other. Each step, every pair of moons nudges each other's velocity by
/// one unit along each axis towards the other (`gravity`), then every moon moves by its velocity.
/// Part 1 asks for the system's total energy after a number of steps; part 2 for how many steps
/// pass before the whole system returns to a state it has been in before.

public extension Vector {
    /// `abs(x) + abs(y) + abs(z)`.
    var sumOfAbsoluteValues: Int {
        abs(x) + abs(y) + abs(z)
    }
}

/// Parses a moon position such as `<x=-1, y=0, z=2>`.
public func parseMoonInput(_ input: String) -> Vector {
    let values = input.dropFirst().dropLast()
        .split(separator: ",")
        .map { Int($0.split(separator: "=")[1]) ?? 0 }
    return Vector(x: values[0], y: values[1], z: values[2])
}

/// Parses one moon position per line.
public func parseMoonInput(_ input: [String]) -> [Vector] {
    input.map { parseMoonInput($0) }
}

/// A moon with a position and velocity in 3D space.
public final class Moon: Hashable {
    public let startPosition: Vector
    public var position: Vector
    public var velocity = Vector.zero
    /// The other moons that pull on this one.
    public var otherMoons = [Moon]()

    public init(_ startPosition: Vector) {
        self.startPosition = startPosition
        position = startPosition
    }

    /// Changes this moon's velocity by one unit per axis towards (or away from) each other moon.
    ///
    /// Only positions are read here, so every moon must have its velocity updated before any moon
    /// moves; otherwise a moon would react to where another moon is *after* it has moved.
    public func applyGravity() {
        var change = Vector.zero
        for other in otherMoons {
            change = change + Vector(
                x: (other.position.x - position.x).signum(),
                y: (other.position.y - position.y).signum(),
                z: (other.position.z - position.z).signum()
            )
        }
        velocity = velocity + change
    }

    /// Moves the moon by its velocity.
    public func move() {
        position = position + velocity
    }

    public static func == (lhs: Moon, rhs: Moon) -> Bool {
        lhs.startPosition == rhs.startPosition
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(startPosition)
    }
}

/// Part 1: the total energy of the system after `steps` steps.
///
/// A moon's energy is its potential energy (sum of absolute position values) times its kinetic
/// energy (sum of absolute velocity values); the system's energy is the sum over all moons.
public func processPositions(moons: [Moon], numberOfSteps steps: Int) -> Int {
    for _ in 0..<steps {
        moons.forEach { $0.applyGravity() }
        moons.forEach { $0.move() }
    }
    return moons.reduce(0) { $0 + ($1.position.sumOfAbsoluteValues * $1.velocity.sumOfAbsoluteValues) }
}

/// Part 2: the number of steps until the system first repeats a previous state.
///
/// The key insight is that the x, y and z axes never influence each other: gravity along x depends
/// only on x positions. So each axis is an independent system with its own cycle length, and the
/// whole system repeats when all three cycles line up, which is the lowest common multiple of the
/// three periods. Simulating the whole system until it repeats would take trillions of steps.
///
/// Each axis' system is also reversible (the previous state can always be worked out from the
/// current one), so the first state to repeat is always the starting state, and the period is
/// simply the number of steps until the axis returns to its start.
///
/// The moons are only read, not moved. `numberOfSteps` is not used: the search always runs until
/// the cycles are found.
public func findRepeatingOrbits(moons: [Moon], numberOfSteps steps: Int) -> Int {
    let periods = [\Vector.x, \Vector.y, \Vector.z].map { axis in
        axisPeriod(of: moons.map { $0.position[keyPath: axis] })
    }
    return lowestCommonMultiple(periods)
}

/// How many steps a one-dimensional system of moons takes to return to its starting positions
/// and zero velocities.
private func axisPeriod(of startPositions: [Int]) -> Int {
    var positions = startPositions
    var velocities = [Int](repeating: 0, count: positions.count)
    var steps = 0

    repeat {
        for i in positions.indices {
            for j in positions.indices {
                velocities[i] += (positions[j] - positions[i]).signum()
            }
        }
        for i in positions.indices {
            positions[i] += velocities[i]
        }
        steps += 1
    } while positions != startPositions || velocities.contains(where: { $0 != 0 })

    return steps
}
