import Foundation
import StandardLibraries

public struct Day19 {
    public init() {}
    
    public func part1(_ input: [String]) -> Int {
        let (workflow, parts) = parse(input)
        var result = 0

        for part in parts {
            if case .accept = process(part: part, workflow: workflow, id: "in") {
                result += part.value
            }
        }
        
        return result
    }
    
    public func part2(_ input: [String]) -> Int {
        let (workflow, _) = parse(input)
        let full = Dictionary(uniqueKeysWithValues: "xmas".map { ($0, 1...4000) })
        return countAccepted(ranges: full, result: .map("in"), workflow: workflow)
    }
    
    /// The number of rating combinations within `ranges` that end up accepted, found by splitting
    /// the ranges at each rule rather than testing combinations individually.
    func countAccepted(ranges: [Character: ClosedRange<Int>], result: Result, workflow: [String: Workflow]) -> Int {
        switch result {
            case .reject:
                return 0
                
            case .accept:
                return ranges.values.reduce(1) { $0 * $1.count }
                
            case let .map(id):
                var remaining = ranges
                var total = 0
                
                for rule in workflow[id]!.rules {
                    guard let key = rule.instrumentType.rawValue.first, rule.instrumentType != .any else {
                        total += countAccepted(ranges: remaining, result: rule.result, workflow: workflow)
                        break
                    }
                    
                    let range = remaining[key]!
                    let matching: ClosedRange<Int>?
                    let other: ClosedRange<Int>?
                    if rule.calculation == .lessThan {
                        matching = range.lowerBound < rule.value ? range.lowerBound...min(range.upperBound, rule.value - 1) : nil
                        other = range.upperBound >= rule.value ? max(range.lowerBound, rule.value)...range.upperBound : nil
                    } else {
                        matching = range.upperBound > rule.value ? max(range.lowerBound, rule.value + 1)...range.upperBound : nil
                        other = range.lowerBound <= rule.value ? range.lowerBound...min(range.upperBound, rule.value) : nil
                    }
                    
                    if let matching {
                        var split = remaining
                        split[key] = matching
                        total += countAccepted(ranges: split, result: rule.result, workflow: workflow)
                    }
                    guard let other else { break }
                    remaining[key] = other
                }
                
                return total
        }
    }
    
    func process(part: Part, workflow: [String: Workflow], id: String) -> Result {
        let work = workflow[id]!
        
        var result: Result?
        outerloop: for rule in work.rules {
            switch rule.instrumentType {
                case .cool:
                    if rule.calculation.process(value: part.x, check: rule.value) {
                        result = rule.result
                        break outerloop
                    }
                case .musical:
                    if rule.calculation.process(value: part.m, check: rule.value) {
                        result = rule.result
                        break outerloop
                    }
                case .aerodynamic:
                    if rule.calculation.process(value: part.a, check: rule.value) {
                        result = rule.result
                        break outerloop
                    }
                case .shiny:
                    if rule.calculation.process(value: part.s, check: rule.value) {
                        result = rule.result
                        break outerloop
                    }
                case .any:
                    result = rule.result
                    break outerloop
            }
        }
        
        switch result {
            case .accept:
                return .accept
                
            case .reject:
                return .reject
                
            case let .map(nextID):
                return process(part: part, workflow: workflow, id: nextID)
                
            default:
                assertionFailure("oops")
                return .reject
        }
    }
    
    enum InstrumentType: String, CaseIterable {
        case cool = "x"
        case musical = "m"
        case aerodynamic = "a"
        case shiny = "s"
        case any = ""
    }
    
    enum Calculation: String, CaseIterable {
        case greaterThan = ">"
        case lessThan = "<"
        case none = ""
        
        func process(value: Int, check: Int) -> Bool {
            switch self {
                case .greaterThan:
                    value > check
                case .lessThan:
                    value < check
                case .none:
                    false
            }
        }
        
        var inverse: Calculation {
            switch self {
                case .greaterThan: .lessThan
                case .lessThan: .greaterThan
                case .none: .none
            }
        }
    }
    
    enum Result: Equatable, CustomStringConvertible {
        case accept
        case reject
        case map(String)
        
        static func from(_ value: String) -> Result {
            switch value {
            case "A":
                Result.accept
                
            case "R":
                Result.reject
                
            default:
                Result.map(value)
            }
        }
        
        var description: String {
            switch self {
                case .reject: "R"
                case .accept: "A"
                case let .map(id): id
            }
        }
    }
    
    // ex{x>10:one,m<20:two,a>30:R,A}
    struct Workflow {
        let id: String      // ex
        let rules: [Rule]   // x>10:one  m<20:two  a>30:R  A
    }
    
    struct Rule: CustomStringConvertible {
        let instrumentType: InstrumentType
        let calculation: Calculation
        let value: Int
        let result: Result
        
        init(instrumentType: InstrumentType, calculation: Calculation, value: Int, result: Result) {
            self.instrumentType = instrumentType
            self.calculation = calculation
            self.value = value
            self.result = result
        }
        
        init(result: Result) {
            self.instrumentType = .any
            self.calculation = .none
            self.value = 0
            self.result = result
        }
        
        var description: String {
            "\(instrumentType.rawValue)\(calculation.rawValue)\(value):\(result)"
        }
    }
    
    struct Part {
        let x: Int
        let m: Int
        let a: Int
        let s: Int
        
        var value: Int {
            x + m + a + s
        }
    }
}

extension Day19 {
    func parse(_ input: [String]) -> ([String: Workflow], [Part]) {
        var workflows = [String: Workflow]()
        let lists = input.split(separator: "")
        
        for line in lists[0] {
            let components = line.components(separatedBy: CharacterSet(arrayLiteral: "{", ",", "}")).dropLast()
            let id = components[0]
            var rules = [Rule]()
            outerloop: for i in (1..<components.count) {
                let item = components[i]
                let parts = item.components(separatedBy: ":")
                
                // handle final result
                if parts.count == 1 {
                    let result = Result.from(parts[0])
                    let rule = Rule(instrumentType: .any, calculation: .none, value: 0, result: result)
                    rules.append(rule)
                    continue
                }
                
                // x>10:one
                let result = Result.from(parts[1])
                for calc in Calculation.allCases {
                    let lr = parts[0].components(separatedBy: calc.rawValue)
                    if lr.count == 2 {
                        let rule = Rule(instrumentType: InstrumentType(rawValue: lr[0]) ?? .any, calculation: calc, value: Int(lr[1])!, result: result)
                        rules.append(rule)
                        continue outerloop
                    }
                }
                
                assertionFailure("oops")
            }
            let workflow = Workflow(id: id, rules: rules)
            workflows[id] = workflow
        }
        
        var parts = [Part]()
        for line in lists[1] {
            let components = line.dropFirst().dropLast().components(separatedBy: CharacterSet(arrayLiteral: "=", ","))
            let part = Part(x: Int(components[1])!, m: Int(components[3])!, a: Int(components[5])!, s: Int(components[7])!)
            parts.append(part)
        }
        
        return (workflows, parts)
    }
}
