import StandardLibraries

/// Day 21: RPG Simulator 20XX.
///
/// The player buys equipment (exactly one weapon, optionally one armor, and up to two rings) and
/// fights a boss. Part 1 asks for the cheapest gear that still wins; part 2 for the most expensive
/// gear that still loses. Few combinations exist, so every loadout is simulated.
public struct Day21 {
    public init() {}

    /// A piece of equipment from the shop.
    public struct Item: Equatable {
        public let name: String
        public let cost: Int
        public let damage: Int
        public let armor: Int

        /// Creates an item from `(name, cost, damage, armor)`, the column order of the shop table.
        public init(_ input: (String, Int, Int, Int)) {
            name = input.0
            cost = input.1
            damage = input.2
            armor = input.3
        }

        public static func == (lhs: Day21.Item, rhs: Day21.Item) -> Bool {
            lhs.name == rhs.name
        }
    }

    /// A fighter. This is a class because a fight reduces `hitPoints` in place.
    public class Character: Equatable {
        public let name: String
        public var hitPoints: Int
        public let damage: Int
        public let armor: Int

        public init(name: String, hitPoints: Int, damage: Int, armor: Int) {
            self.name = name
            self.hitPoints = hitPoints
            self.damage = damage
            self.armor = armor
        }

        /// Hits `target` for this character's damage minus the target's armor (never below zero).
        public func attack(target: Character) {
            target.hitPoints -= max(0, damage - target.armor)
        }

        public static func == (lhs: Character, rhs: Character) -> Bool {
            lhs.name == rhs.name
        }

        /// A fresh copy, so one fight doesn't use up the original's hit points.
        public func clone() -> Character {
            Character(name: name, hitPoints: hitPoints, damage: damage, armor: armor)
        }
    }

    /// One combination of equipment, reduced to the totals that matter.
    private struct Loadout {
        let cost: Int
        let damage: Int
        let armor: Int
    }

    /// Part 1: the least gold that can be spent and still win the fight.
    public func part1(boss: Character, weapons: [Item], armor: [Item], rings: [Item]) -> Int {
        loadouts(weapons: weapons, armor: armor, rings: rings)
            .filter { playerWins(with: $0, against: boss) }
            .map(\.cost)
            .min() ?? Int.max
    }

    /// Part 2: the most gold that can be spent and still lose the fight.
    public func part2(boss: Character, weapons: [Item], armor: [Item], rings: [Item]) -> Int {
        loadouts(weapons: weapons, armor: armor, rings: rings)
            .filter { !playerWins(with: $0, against: boss) }
            .map(\.cost)
            .max() ?? 0
    }

    /// Every legal purchase: one weapon, one armor and two rings.
    ///
    /// "No armor" and "no ring" are modelled as zero-cost items called `none`, so every loadout
    /// has the same shape. Two rings must be different, except for `none`, which can be "worn" twice.
    private func loadouts(weapons: [Item], armor: [Item], rings: [Item]) -> [Loadout] {
        var result = [Loadout]()

        for weapon in weapons {
            for armorItem in armor {
                for first in rings.indices {
                    for second in first..<rings.count where first != second || rings[first].name == "none" {
                        let items = [weapon, armorItem, rings[first], rings[second]]
                        result.append(Loadout(
                            cost: items.reduce(0) { $0 + $1.cost },
                            damage: items.reduce(0) { $0 + $1.damage },
                            armor: items.reduce(0) { $0 + $1.armor }
                        ))
                    }
                }
            }
        }
        return result
    }

    private func playerWins(with loadout: Loadout, against boss: Character) -> Bool {
        let player = Character(name: "Player", hitPoints: 100, damage: loadout.damage, armor: loadout.armor)
        return fight(player: player, boss: boss.clone()) == player
    }

    /// Plays the fight turn by turn, player first, until someone reaches zero hit points.
    ///
    /// - Returns: The survivor.
    func fight(player: Character, boss: Character) -> Character {
        var isPlayerTurn = true
        while player.hitPoints > 0 && boss.hitPoints > 0 {
            if isPlayerTurn {
                player.attack(target: boss)
            } else {
                boss.attack(target: player)
            }
            isPlayerTurn.toggle()
        }
        return player.hitPoints > 0 ? player : boss
    }
}
