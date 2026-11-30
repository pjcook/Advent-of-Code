import Foundation
import StandardLibraries

public struct Day13 {
    public init() {}
    
    public func part1(_ input: [String]) -> Int {
        let games = parse(input)
        var results = 0
        
        for game in games {
            results += solve(game, adjusted: false)
        }
        
        return results
    }
    
    public func part2(_ input: [String]) -> Int {
        let games = parse(input)
        var results = 0
        
        for game in games {
            results += solve(game, adjusted: true)
        }
        
        return results
    }
    
    public func part2b(_ input: [String]) -> Int {
        let games = parse(input)
        var results = 0
        
        for game in games {
            results += solve(game, adjusted: true)
        }
        
        return results
    }
    
    struct Game: Hashable {
        let a: Point
        let b: Point
        let prize: Point
    }
    
    struct Option: Hashable {
        let a: Int
        let b: Int
    }
}

extension Day13 {
    func parse(_ input: [String]) -> [Game] {
        var input = input
        var games = [Game]()
        
        while !input.isEmpty {
            let a = input.removeFirst().replacingOccurrences(of: "Button A: X+", with: "").replacingOccurrences(of: " Y+", with: "").components(separatedBy: ",").map { Int($0)! }
            let b = input.removeFirst().replacingOccurrences(of: "Button B: X+", with: "").replacingOccurrences(of: " Y+", with: "").components(separatedBy: ",").map { Int($0)! }
            let prize = input.removeFirst().replacingOccurrences(of: "Prize: X=", with: "").replacingOccurrences(of: " Y=", with: "").components(separatedBy: ",").map { Int($0)! }
            
            let game = Game(a: Point(a[0], a[1]), b: Point(b[0], b[1]), prize: Point(prize[0], prize[1]))
            games.append(game)
            
            if !input.isEmpty {
                input.removeFirst()
            }
        }
        
        return games
    }
    
    /// Solves the two simultaneous equations `a * ax + b * bx = px` and `a * ay + b * by = py`
    /// directly (Cramer's rule), returning the cost if both press counts are whole numbers.
    func solve(_ game: Game, adjusted: Bool) -> Int {
        let offset = adjusted ? 10000000000000 : 0
        let px = game.prize.x + offset
        let py = game.prize.y + offset
        let determinant = game.a.x * game.b.y - game.a.y * game.b.x
        guard determinant != 0 else { return solveBruteForce(game, adjusted: adjusted) }
        
        let aNumerator = px * game.b.y - py * game.b.x
        let bNumerator = game.a.x * py - game.a.y * px
        guard aNumerator % determinant == 0, bNumerator % determinant == 0 else { return 0 }
        
        let a = aNumerator / determinant
        let b = bNumerator / determinant
        guard a >= 0, b >= 0 else { return 0 }
        return a * 3 + b
    }
    
    /// Used when the buttons move in the same direction, so there is not a single solution.
    func solveBruteForce(_ game: Game, adjusted: Bool) -> Int {
        // prioritise button `b` because it's cheaper to push
        let valueX = adjusted ? game.prize.x + 10000000000000 : game.prize.x
        let valueY = adjusted ? game.prize.y + 10000000000000 : game.prize.y
        let maxPushes = valueX / game.b.x + 1
        
        for i in (0..<maxPushes).reversed() {
            if (valueX - (game.b.x * i)) % game.a.x == 0 {
                let option = Option(a: (valueX - (game.b.x * i)) / game.a.x, b: i)
                if game.b.y * i + game.a.y * option.a == valueY {
                    return option.a * 3 + option.b
                }
            }
        }
        
        
        return 0
    }
//    
//    func solve2(_ game: Game, adjusted: Bool) -> Int {
//        let a = solve(game.prize.x, a: game.a.x, b: game.b.x, adjusted: adjusted)
//        if a.isEmpty { return 0 }
//        
//        let b = solve(game.prize.y, a: game.a.y, b: game.b.y, adjusted: adjusted)
//        if b.isEmpty { return 0 }
//        
//        for option in a.reversed() {
//            if b.contains(option) {
//                return option.a * 3 + option.b
//            }
//        }
//        
//        return 0
//    }
//    
//    func solve(_ value: Int, a: Int, b: Int, adjusted: Bool) -> [Option] {
//        // prioritise button `b` because it's cheaper to push
//        let value = adjusted ? value + 10000000000000 : value
//        var options = [Option]()
//        let maxPushes = value / b + 1
//        
//        for i in 0..<maxPushes {
//            if (value - (b * i)) % a == 0 {
//                let option = Option(a: (value - (b * i)) / a, b: i)
//                options.append(option)
//            }
//        }
//        
//        return options
//    }
}
