import StandardLibraries

/// The name of a chemical, such as `ORE`, `FUEL` or `A`.
public typealias IngredientID = String

public extension IngredientID {
    /// The raw material that every reaction chain ultimately consumes.
    static let ore = "ORE"
    static let fuel = "FUEL"
}

/// An amount of a chemical, such as `7 A`.
public struct Ingredient {
    public let id: IngredientID
    public let value: Int

    public init(id: IngredientID, value: Int) {
        self.id = id
        self.value = value
    }

    /// Parses text of the form `7 A`.
    fileprivate init(parsing text: Substring) {
        let elements = text.split(separator: " ")
        guard elements.count == 2, let value = Int(elements[0]) else {
            preconditionFailure("Invalid ingredient: \(text)")
        }
        id = String(elements[1])
        self.value = value
    }
}

/// A reaction: some ingredients are combined to make a quantity of one new chemical.
public struct Recipe {
    /// The chemical produced, and how much of it one reaction makes.
    public let ingredient: Ingredient
    /// What one reaction consumes.
    public let requiredIngredients: [Ingredient]

    /// Whether the reaction is made directly from ore.
    public var isBaseRecipe: Bool {
        requiredIngredients.contains { $0.id == .ore }
    }

    /// Creates a recipe from the text either side of `=>`: the inputs, then the output.
    public init(_ parts: [String]) {
        ingredient = Ingredient(parsing: parts[1].trimmingPrefix(" "))
        requiredIngredients = parts[0].split(separator: ",").map { Ingredient(parsing: $0.trimmingPrefix(" ")) }
    }
}

/// Parses lines such as `7 A, 1 B => 1 C` into recipes.
public func parseMineralInput(_ input: [String]) -> [Recipe] {
    input.map { line in
        Recipe(line.replacing("=>", with: ">").split(separator: ">").map(String.init))
    }
}

/// Day 14: Space Stoichiometry.
///
/// A list of reactions turns ore into fuel through intermediate chemicals. Each reaction makes a
/// fixed batch size, so you often have to make more than you need and keep the surplus. Part 1
/// asks how much ore is needed for one unit of fuel; part 2 how much fuel a trillion ore makes.
///
/// To price a chemical, work from the final product back towards ore: work out how many batches
/// of its recipe are needed, which creates demand for its ingredients, and so on. Surplus from
/// rounding up to whole batches is banked in `spare` and used before making anything more, which
/// is what makes the answer the same whichever order the demands are processed in.
public final class OreCalculator {
    public let recipes: [Recipe]
    /// Recipes keyed by the chemical they make.
    private let recipeByProduct: [IngredientID: Recipe]

    public init(recipes: [Recipe]) {
        self.recipes = recipes
        recipeByProduct = Dictionary(recipes.map { ($0.ingredient.id, $0) }) { first, _ in first }
    }

    /// Part 1: the ore needed to make `ingredient.value` units of `ingredient.id`.
    ///
    /// Keeps a queue of chemicals that are still wanted. Each is first satisfied from spare stock,
    /// then by running its recipe enough whole times to cover what is left (any overproduction
    /// goes to spare). Each run adds demand for its ingredients, until only ore remains.
    public func calculate(_ ingredient: Ingredient) -> Int {
        oreRequired(for: ingredient.id, amount: ingredient.value)
    }

    /// Part 2: the most units of `ingredient.id` that `maxOre` ore can make.
    ///
    /// Ore cost never goes down as the amount grows, so the largest affordable amount can be
    /// found by binary search. The upper bound is doubled until it is too expensive. This takes
    /// a few dozen cost calculations rather than producing fuel a unit at a time.
    public func calculateMaxFuel(_ ingredient: Ingredient, _ maxOre: Int) -> Int {
        var affordable = 0
        var tooMany = max(1, ingredient.value)
        while oreRequired(for: ingredient.id, amount: tooMany) <= maxOre {
            affordable = tooMany
            tooMany *= 2
        }

        while tooMany - affordable > 1 {
            let middle = (affordable + tooMany) / 2
            if oreRequired(for: ingredient.id, amount: middle) <= maxOre {
                affordable = middle
            } else {
                tooMany = middle
            }
        }

        return affordable
    }

    /// The recipe that makes `id`.
    public func findRecipe(_ id: IngredientID) -> Recipe {
        guard let recipe = recipeByProduct[id] else {
            preconditionFailure("No recipe produces \(id)")
        }
        return recipe
    }

    /// The ore needed to make `amount` units of `id`, starting with no spare stock.
    private func oreRequired(for id: IngredientID, amount: Int) -> Int {
        var ore = 0
        var spare = [IngredientID: Int]()
        // The total still wanted of each chemical, and the chemicals waiting to be processed.
        var outstanding = [id: amount]
        var queue: Queue = [id]

        while let chemical = queue.dequeue() {
            guard let wanted = outstanding.removeValue(forKey: chemical) else { continue }

            let fromSpare = min(spare[chemical, default: 0], wanted)
            spare[chemical, default: 0] -= fromSpare
            let shortfall = wanted - fromSpare
            guard shortfall > 0 else { continue }

            let recipe = findRecipe(chemical)
            let batchSize = recipe.ingredient.value
            let batches = (shortfall + batchSize - 1) / batchSize
            spare[chemical, default: 0] += batches * batchSize - shortfall

            for input in recipe.requiredIngredients {
                let required = input.value * batches
                if input.id == .ore {
                    ore += required
                } else {
                    if outstanding[input.id] == nil { queue.enqueue(input.id) }
                    outstanding[input.id, default: 0] += required
                }
            }
        }

        return ore
    }
}
