import StandardLibraries

/// Day 15: Science for Hungry People.
///
/// Mix exactly 100 teaspoons of ingredients to make the highest-scoring cookie. A cookie's score
/// is the product of its total capacity, durability, flavor and texture (each floored at zero).
/// With few ingredients, every way to split 100 teaspoons can be tried.
public struct Day15 {
    public init() {}

    public struct Ingredient {
        let name: String
        let capacity: Int
        let durability: Int
        let flavor: Int
        let texture: Int
        let calories: Int

        /// Creates an ingredient from its five properties in the order they appear in the input:
        /// capacity, durability, flavor, texture, calories.
        public init(name: String, characteristics: [(String, Int)]) {
            self.name = name
            self.capacity = characteristics[0].1
            self.durability = characteristics[1].1
            self.flavor = characteristics[2].1
            self.texture = characteristics[3].1
            self.calories = characteristics[4].1
        }
    }

    private static let totalTeaspoons = 100

    /// Part 1: the best score of any recipe.
    public func part1(_ input: [String]) -> Int {
        bestScore(of: parse(input), requiredCalories: nil)
    }

    /// Part 2: the best score of any recipe that has exactly 500 calories.
    public func part2(_ input: [String]) -> Int {
        bestScore(of: parse(input), requiredCalories: 500)
    }

    /// Tries every split of 100 teaspoons across the ingredients and returns the highest score.
    ///
    /// - Parameter requiredCalories: When set, recipes with any other calorie total are skipped.
    private func bestScore(of ingredients: [Ingredient], requiredCalories: Int?) -> Int {
        var best = -1

        /// Hands out the remaining teaspoons one ingredient at a time. The last ingredient has no
        /// choice: it receives whatever is left, which guarantees the total is exactly 100.
        func distribute(_ index: Int, remaining: Int, amounts: [Int]) {
            if index == ingredients.count - 1 {
                let recipe = amounts + [remaining]
                best = max(best, score(of: recipe, ingredients: ingredients, requiredCalories: requiredCalories) ?? best)
                return
            }
            for amount in 0...remaining {
                distribute(index + 1, remaining: remaining - amount, amounts: amounts + [amount])
            }
        }

        distribute(0, remaining: Self.totalTeaspoons, amounts: [])
        return best
    }

    /// The cookie score for a recipe, or `nil` if it doesn't meet the calorie requirement.
    ///
    /// Each property total is the sum of (teaspoons × property). Negative totals count as zero,
    /// which makes the whole product zero.
    private func score(of amounts: [Int], ingredients: [Ingredient], requiredCalories: Int?) -> Int? {
        func total(_ property: KeyPath<Ingredient, Int>) -> Int {
            max(0, zip(amounts, ingredients).reduce(0) { $0 + $1.0 * $1.1[keyPath: property] })
        }

        if let requiredCalories, total(\.calories) != requiredCalories { return nil }
        return total(\.capacity) * total(\.durability) * total(\.flavor) * total(\.texture)
    }

    /// Reads lines such as `Sugar: capacity 3, durability 0, flavor 0, texture -3, calories 2`.
    public func parse(_ input: [String]) -> [Ingredient] {
        input.filter { !$0.isEmpty }.map { line in
            let parts = line.components(separatedBy: ": ")
            let characteristics: [(String, Int)] = parts[1].components(separatedBy: ", ").map {
                let words = $0.split(separator: " ")
                return (String(words[0]), Int(words[1])!)
            }
            return Ingredient(name: parts[0], characteristics: characteristics)
        }
    }
}
