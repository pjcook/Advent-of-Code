// Day 1: The Tyranny of the Rocket Equation.
//
// Each module needs fuel based on its mass: divide by three, round down, subtract two. The puzzle
// asks for the total fuel for every module, first counting only the module's own fuel, then also
// counting the fuel needed to carry that fuel.

/// The fuel needed to lift `mass` alone: divide by three, round down, subtract two.
///
/// Small masses give a negative result, so callers that need a physical amount must clamp it.
public func basicFuelCalculation(mass: Int) -> Int {
    (mass / 3) - 2
}

/// The fuel needed for `mass` including the fuel for the fuel itself.
///
/// Fuel has mass too, so the fuel for a module needs its own fuel, and so on. Each extra layer is
/// smaller than the last, so recursing until the requirement drops to zero or below terminates.
public func calculateFuelRequired(mass: Int) -> Int {
    let fuel = basicFuelCalculation(mass: mass)
    guard fuel > 0 else { return 0 }
    return fuel + calculateFuelRequired(mass: fuel)
}

/// The total fuel (including fuel for the fuel) for every module mass in `input`.
public func calculateFuelRequired(input: [Int]) -> Int {
    input.reduce(0) { $0 + calculateFuelRequired(mass: $1) }
}
