import Foundation

/// A linear equation with whole-number coefficients: each variable multiplied by its coefficient,
/// all added together, equals `total`.
///
/// `2a + 3b - c = 7` is `coefficients: [a: 2, b: 3, c: -1], total: 7`. A variable that isn't
/// mentioned has coefficient `0` and is simply left out.
///
/// ```swift
/// // 94a + 22b = 8400
/// let equation = LinearEquation(["a": 94, "b": 22], total: 8400)
/// ```
///
/// Use ``LinearEquationSolver`` to solve a set of these.
public struct LinearEquation<Variable: Hashable & Comparable>: Equatable {
    /// The coefficient of each variable. Variables with a coefficient of `0` should be omitted.
    public var coefficients: [Variable: Int]

    /// The value the weighted sum of the variables equals.
    public var total: Int

    public init(coefficients: [Variable: Int], total: Int) {
        self.coefficients = coefficients
        self.total = total
    }

    /// Creates an equation from a list of terms.
    ///
    /// Terms may repeat a variable (their coefficients are added together) and terms that cancel
    /// out to zero are dropped, so `[a: 1, b: -1, a: 1]` is `2a - b`.
    public init(_ terms: KeyValuePairs<Variable, Int>, total: Int) {
        var coefficients = [Variable: Int]()
        for (variable, coefficient) in terms {
            coefficients[variable, default: 0] += coefficient
        }
        self.coefficients = coefficients.filter { $0.value != 0 }
        self.total = total
    }

    /// Drops zero terms and divides every coefficient and the total by their greatest common
    /// divisor.
    ///
    /// Elimination multiplies equations together, so without this the numbers grow with every
    /// step and eventually overflow.
    public mutating func normalise() {
        coefficients = coefficients.filter { $0.value != 0 }
        let divisor = coefficients.values.reduce(abs(total)) {
            greatestCommonDivisor($0, $1)
        }
        if divisor > 1 {
            for variable in coefficients.keys {
                coefficients[variable]? /= divisor
            }
            total /= divisor
        }
    }
}

/// Solves a system of ``LinearEquation``s using whole-number Gaussian elimination.
///
/// Add every equation, then ask for the value of the variables you care about. Unlike working
/// out values by following definitions, this works whatever order the equations are in, uses
/// equations "backwards", and copes with the same unknown being described more than once.
///
/// ```swift
/// // 94a + 22b = 8400
/// // 34a + 67b = 5400
/// var solver = LinearEquationSolver<String>()
/// solver.add(LinearEquation(["a": 94, "b": 22], total: 8400))
/// solver.add(LinearEquation(["a": 34, "b": 67], total: 5400))
/// solver.value(of: "a")   // 80
/// solver.value(of: "b")   // 40
/// ```
///
/// Everything is whole-number arithmetic, so a variable whose value isn't a whole number is
/// reported as unsolved rather than rounded. Very large systems may eventually overflow `Int`.
public struct LinearEquationSolver<Variable: Hashable & Comparable> {
    /// One equation per variable that has been solved for, which mentions that variable.
    ///
    /// A pivot never mentions a variable that became a pivot before it, so substituting pivots
    /// into an equation always terminates.
    private var pivots: [Variable: LinearEquation<Variable>] = [:]

    public init() {}

    /// Adds an equation to the system.
    ///
    /// An equation already implied by the others adds nothing and is ignored.
    ///
    /// - Returns: `false` if the equation contradicts the ones already added (it reduces to
    ///   something like `0 = 5`), in which case it is not added.
    @discardableResult
    public mutating func add(_ equation: LinearEquation<Variable>) -> Bool {
        var reduced = reduce(equation)
        reduced.normalise()
        guard let variable = reduced.coefficients.keys.min() else {
            return reduced.total == 0
        }
        pivots[variable] = reduced
        return true
    }

    /// The value of `variable`, or `nil` if the equations added so far don't pin it down to a
    /// single whole number.
    public func value(of variable: Variable) -> Int? {
        guard let pivot = pivots[variable] else { return nil }

        // The pivot for `variable` must not be substituted into itself, or it cancels to nothing.
        let reduced = reduce(pivot, excluding: variable)
        guard reduced.coefficients.count == 1,
              let coefficient = reduced.coefficients[variable],
              reduced.total % coefficient == 0 else { return nil }
        return reduced.total / coefficient
    }

    /// Rewrites `equation` so that no variable (other than `skip`) that has a pivot remains.
    private func reduce(_ equation: LinearEquation<Variable>, excluding skip: Variable? = nil) -> LinearEquation<Variable> {
        var result = equation
        while let (variable, pivot) = nextPivot(in: result, excluding: skip) {
            result = eliminate(variable, from: result, using: pivot)
        }
        return result
    }

    private func nextPivot(
        in equation: LinearEquation<Variable>,
        excluding skip: Variable?
    ) -> (variable: Variable, pivot: LinearEquation<Variable>)? {
        for variable in equation.coefficients.keys where variable != skip {
            if let pivot = pivots[variable] {
                return (variable, pivot)
            }
        }
        return nil
    }

    /// Combines two equations so that `variable` cancels out.
    ///
    /// Each equation is multiplied by the other's coefficient for `variable` before subtracting,
    /// which avoids fractions.
    private func eliminate(
        _ variable: Variable,
        from equation: LinearEquation<Variable>,
        using pivot: LinearEquation<Variable>
    ) -> LinearEquation<Variable> {
        let equationFactor = equation.coefficients[variable, default: 0]
        let pivotFactor = pivot.coefficients[variable, default: 0]

        var result = LinearEquation<Variable>(
            coefficients: [:],
            total: equation.total * pivotFactor - pivot.total * equationFactor
        )
        for (key, value) in equation.coefficients {
            result.coefficients[key, default: 0] += value * pivotFactor
        }
        for (key, value) in pivot.coefficients {
            result.coefficients[key, default: 0] -= value * equationFactor
        }
        result.normalise()
        return result
    }
}
