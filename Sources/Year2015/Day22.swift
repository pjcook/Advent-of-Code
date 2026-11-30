import StandardLibraries

/// Day 22: Wizard Simulator 20XX.
///
/// A wizard fights a boss in turns, casting one spell per turn. Spells cost mana, and some leave
/// an effect that lasts several turns. The puzzle asks for the least mana that can still win.
///
/// The fight has too many possible spell sequences to try blindly, so it is searched with
/// Dijkstra's algorithm: a priority queue always continues the fight that has spent the least
/// mana so far, which means the first win found is the cheapest.
public struct Day22 {
    public init() {}

    /// A spell. Spells with a `duration` of zero take effect instantly; others become an effect
    /// that applies at the start of each of the next `duration` turns.
    public struct MagicItem: Hashable {
        public let name: String
        public let cost: Int
        public let damage: Int
        public let armor: Int
        public let healing: Int
        public let duration: Int
        public let mana: Int

        public static let magicMissile = MagicItem(name: "Magic missile", cost: 53, damage: 4, armor: 0, healing: 0, duration: 0, mana: 0)
        public static let drain = MagicItem(name: "Drain", cost: 73, damage: 2, armor: 0, healing: 2, duration: 0, mana: 0)
        public static let shield = MagicItem(name: "Shield", cost: 113, damage: 0, armor: 7, healing: 0, duration: 6, mana: 0)
        public static let poison = MagicItem(name: "Poison", cost: 173, damage: 3, armor: 0, healing: 0, duration: 6, mana: 0)
        public static let recharge = MagicItem(name: "Recharge", cost: 229, damage: 0, armor: 0, healing: 0, duration: 5, mana: 101)
        public static let allSpells = Set([magicMissile, drain, shield, poison, recharge])
    }

    /// The player or the boss, including any spell effects currently active on them.
    public struct Character: Hashable {
        public let name: String
        public var hitPoints: Int
        public var damage: Int
        public var armor: Int
        public var mana: Int
        /// Effects currently running, mapped to the number of turns they have left.
        public var activeSpells = [MagicItem: Int]()
        public var isAlive: Bool { hitPoints > 0 }
        public var isDead: Bool { !isAlive }
        /// The spells cast so far, handy when debugging a winning sequence.
        public var history: [MagicItem] = []

        public init(name: String, hitPoints: Int, damage: Int, armor: Int, mana: Int, activeSpells: [MagicItem: Int] = [:], history: [MagicItem] = []) {
            self.name = name
            self.hitPoints = hitPoints
            self.damage = damage
            self.armor = armor
            self.mana = mana
            self.activeSpells = activeSpells
            self.history = history
        }

        /// Casts `spell` at `target`, paying its mana cost.
        ///
        /// Instant spells hurt the target and heal the caster immediately. Lasting spells are
        /// recorded as an active effect (and raise armor straight away). A spell can't be cast
        /// if the wizard can't afford it or if the same effect is already running.
        ///
        /// - Returns: `true` if the spell was cast.
        @discardableResult
        public mutating func cast(spell: MagicItem, target: inout Character) -> Bool {
            guard mana >= spell.cost && !activeSpells.keys.contains(spell) else { return false }
            history.append(spell)
            mana -= spell.cost
            if spell.duration == 0 {
                target.hitPoints -= spell.damage
                hitPoints += spell.healing
            } else {
                activeSpells[spell] = spell.duration
                armor += spell.armor
            }
            return true
        }

        /// Hard mode: the player loses one hit point at the start of their turn.
        public mutating func turnHardMode() {
            hitPoints -= 1
        }

        /// Applies every active effect for one turn, counting each down and removing it (and its
        /// armor bonus) once it has run out.
        public mutating func takeTurn(target: inout Character) {
            for (spell, remainingTurns) in activeSpells {
                hitPoints += spell.healing
                mana += spell.mana
                target.hitPoints -= spell.damage
                if remainingTurns == 1 {
                    activeSpells.removeValue(forKey: spell)
                    armor -= spell.armor
                } else {
                    activeSpells[spell] = remainingTurns - 1
                }
            }
        }

        /// A melee attack: the attacker's damage minus the target's armor, but never less than zero.
        public func attack(target: inout Character) {
            target.hitPoints -= max(0, damage - target.armor)
        }

        public func clone() -> Character { self }

        /// The spells that can be cast right now: affordable and not already in effect.
        public func possibleSpellOptions(for spells: Set<MagicItem> = MagicItem.allSpells) -> Set<MagicItem> {
            spells.subtracting(activeSpells.keys).filter { $0.cost <= mana }
        }
    }

    /// A snapshot of the fight, used both as a search node and to avoid re-exploring duplicates.
    private struct Match: Hashable {
        let player: Character
        let boss: Character
        let costSoFar: Int
    }

    /// The least mana the player can spend and still win.
    ///
    /// Each queue entry is a fight at the start of the player's turn. For each affordable spell, the
    /// whole round is played: the player's turn, then the boss's (effects apply at the start of
    /// both). A winning round gives a candidate cost; a surviving round goes back in the queue.
    /// Fights that have already spent at least as much as the best win so far are discarded, so
    /// the search ends with the true minimum however the spells happen to be ordered.
    ///
    /// - Parameter isPart2: Plays on hard mode, where the player loses a hit point each turn.
    public func part1(player: Character, boss: Character, isPart2: Bool = false) -> Int {
        var seen = Set<Match>()
        var minCost = Int.max
        let queue = PriorityQueue<Match>()
        queue.enqueue(Match(player: player, boss: boss, costSoFar: 0), priority: 0)

        while let match = queue.dequeue() {
            guard seen.insert(match).inserted, match.costSoFar < minCost else { continue }

            var p = match.player
            if isPart2 {
                p.turnHardMode()
                if p.isDead { continue }
            }
            var b = match.boss
            p.takeTurn(target: &b)

            for spell in p.possibleSpellOptions() {
                var p2 = p
                var b2 = b
                var cost = match.costSoFar
                if p2.cast(spell: spell, target: &b2) {
                    cost += spell.cost
                }
                p2.takeTurn(target: &b2)
                if b2.isAlive {
                    b2.attack(target: &p2)
                }

                if p2.isAlive && b2.isDead {
                    minCost = min(minCost, cost)
                } else if p2.isAlive && b2.isAlive {
                    queue.enqueue(Match(player: p2, boss: b2, costSoFar: cost), priority: cost)
                }
            }
        }

        return minCost
    }

    /// Plays out a fixed list of spells (repeating from the start if the fight outlasts it) and
    /// reports the mana spent, or `-1` if the player dies. Used to replay the puzzle's examples.
    public func fight(player: inout Character, boss: inout Character, spells: [MagicItem]) -> Int {
        var cost = 0
        var spellIndex = 0

        while player.isAlive && boss.isAlive {
            player.takeTurn(target: &boss)
            if player.cast(spell: spells[spellIndex], target: &boss) {
                cost += spells[spellIndex].cost
            }
            player.takeTurn(target: &boss)
            if boss.isAlive {
                boss.attack(target: &player)
            }
            spellIndex = (spellIndex + 1) % spells.count
        }

        return player.isDead ? -1 : cost
    }
}
