import StandardLibraries
import Testing

struct LinearEquationTests {

    // MARK: LinearEquation

    @Test func init_addsRepeatedVariablesAndDropsZeroTerms() {
        let equation = LinearEquation(["a": 1, "b": -1, "a": 1, "c": 3, "c": -3], total: 4)
        #expect(equation.coefficients == ["a": 2, "b": -1])
        #expect(equation.total == 4)
    }

    @Test func normalise_dividesByCommonFactor() {
        var equation = LinearEquation(["a": 4, "b": -6], total: 10)
        equation.normalise()
        #expect(equation == LinearEquation(["a": 2, "b": -3], total: 5))
    }

    @Test func normalise_leavesCoprimeEquationAlone() {
        var equation = LinearEquation(["a": 4, "b": -6], total: 9)
        equation.normalise()
        #expect(equation == LinearEquation(["a": 4, "b": -6], total: 9))
    }

    // MARK: LinearEquationSolver

    @Test func solver_solvesTwoByTwoSystem() {
        var solver = LinearEquationSolver<String>()
        solver.add(LinearEquation(["a": 94, "b": 22], total: 8400))
        solver.add(LinearEquation(["a": 34, "b": 67], total: 5400))
        #expect(solver.value(of: "a") == 80)
        #expect(solver.value(of: "b") == 40)
    }

    @Test func solver_usesEquationsBackwards() {
        // Q is +5 from X, and Q is at 100, so X must be at 95.
        var solver = LinearEquationSolver<String>()
        solver.add(LinearEquation(["Q": 1, "X": -1], total: 5))
        solver.add(LinearEquation(["Q": 1], total: 100))
        #expect(solver.value(of: "X") == 95)
    }

    @Test func solver_doesNotDependOnOrderOfEquations() {
        var solver = LinearEquationSolver<String>()
        solver.add(LinearEquation(["Q": 1], total: 100))
        solver.add(LinearEquation(["Q": 1, "X": -1], total: 5))
        #expect(solver.value(of: "X") == 95)
    }

    @Test func solver_solvesMidpointEquation() {
        // Z is halfway between A and B: 2Z - A - B = 0
        var solver = LinearEquationSolver<String>()
        solver.add(LinearEquation(["Z": 2, "A": -1, "B": -1], total: 0))
        solver.add(LinearEquation(["A": 1], total: 10))
        solver.add(LinearEquation(["Z": 1], total: 25))
        #expect(solver.value(of: "B") == 40)
    }

    @Test func solver_solvesChainOfRelationsBetweenUnknowns() {
        // a = b, b = c + 1, c = 4: nothing is directly known about a until the end.
        var solver = LinearEquationSolver<String>()
        solver.add(LinearEquation(["a": 1, "b": -1], total: 0))
        solver.add(LinearEquation(["b": 1, "c": -1], total: 1))
        solver.add(LinearEquation(["c": 1], total: 4))
        #expect(solver.value(of: "a") == 5)
    }

    @Test func solver_worksWithIntegerVariables() {
        var solver = LinearEquationSolver<Int>()
        solver.add(LinearEquation([1: 1, 2: 1], total: 10))
        solver.add(LinearEquation([1: 1, 2: -1], total: 2))
        #expect(solver.value(of: 1) == 6)
        #expect(solver.value(of: 2) == 4)
    }

    @Test func solver_underdeterminedVariableIsNil() {
        var solver = LinearEquationSolver<String>()
        solver.add(LinearEquation(["a": 1, "b": 1], total: 10))
        #expect(solver.value(of: "a") == nil)
        #expect(solver.value(of: "b") == nil)
    }

    @Test func solver_unknownVariableIsNil() {
        let solver = LinearEquationSolver<String>()
        #expect(solver.value(of: "a") == nil)
    }

    @Test func solver_nonWholeNumberSolutionIsNil() {
        var solver = LinearEquationSolver<String>()
        solver.add(LinearEquation(["a": 2], total: 5))
        #expect(solver.value(of: "a") == nil)
    }

    @Test func solver_negativeSolution() {
        var solver = LinearEquationSolver<String>()
        solver.add(LinearEquation(["a": -3], total: 12))
        #expect(solver.value(of: "a") == -4)
    }

    @Test func add_reportsRedundantEquationAsConsistent() {
        var solver = LinearEquationSolver<String>()
        let first = solver.add(LinearEquation(["a": 1], total: 3))
        let second = solver.add(LinearEquation(["a": 2], total: 6))
        #expect(first)
        #expect(second)
        #expect(solver.value(of: "a") == 3)
    }

    @Test func add_reportsContradictionAndIgnoresIt() {
        var solver = LinearEquationSolver<String>()
        solver.add(LinearEquation(["a": 1], total: 3))
        let accepted = solver.add(LinearEquation(["a": 1], total: 4))
        #expect(!accepted)
        #expect(solver.value(of: "a") == 3)
    }
}
