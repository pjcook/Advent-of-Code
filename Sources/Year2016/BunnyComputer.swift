//
//  File.swift
//  AdventOfCode
//
//  Created by PJ on 01/01/2025.
//

import Foundation
import StandardLibraries

public final class BunnyComputer {
    public var a: Int
    public var b: Int
    public var c: Int
    public var d: Int
    private var instructionPointer: Int = 0
    private var program: [BunnyComputerInstruction] = []
    private var outputTo: ((Int) -> Bool)?
    private var shouldTerminate = false
    
    public init(a: Int = 0, b: Int = 0, c: Int = 0, d: Int = 0) {
        self.a = a
        self.b = b
        self.c = c
        self.d = d
    }
    
    public func reset(a: Int = 0, b: Int = 0, c: Int = 0, d: Int = 0) {
        self.a = a
        self.b = b
        self.c = c
        self.d = d
        instructionPointer = 0
        shouldTerminate = false
    }
    
    public func connectOutput(to: ((Int) -> Bool)?) {
        outputTo = to
    }
    
    public func execute(program input: [BunnyComputerInstruction]) {
        program = input

        while !shouldTerminate, instructionPointer < program.count {
            if multiplyLoopShortcut() || addLoopShortcut() { continue }
            let instruction = program[instructionPointer]
            process(instruction: instruction)
        }
    }
    
    /// Recognises the `inc x; dec y; jnz y -2` loop, which adds `y` to `x`, and performs it in a
    /// single step. The program is checked on every call as `tgl` can rewrite it while running.
    private func addLoopShortcut() -> Bool {
        guard instructionPointer + 2 < program.count,
              case let .increase(.register(x)) = program[instructionPointer],
              case let .decrease(.register(y)) = program[instructionPointer + 1],
              case let .jump(.register(counter), .value(-2)) = program[instructionPointer + 2],
              y == counter, x != y else { return false }
        
        let amount = self[y]
        guard amount > 0 else { return false }
        self[x] += amount
        self[y] = 0
        instructionPointer += 3
        return true
    }
    
    /// Recognises `cpy s c; inc x; dec c; jnz c -2; dec d; jnz d -5`, which adds `s * d` to `x`,
    /// and performs it in a single step.
    private func multiplyLoopShortcut() -> Bool {
        guard instructionPointer + 5 < program.count,
              case let .copy(source, .register(c)) = program[instructionPointer],
              case let .increase(.register(x)) = program[instructionPointer + 1],
              case let .decrease(.register(c2)) = program[instructionPointer + 2],
              case let .jump(.register(counter), .value(-2)) = program[instructionPointer + 3],
              case let .decrease(.register(d)) = program[instructionPointer + 4],
              case let .jump(.register(outerCounter), .value(-5)) = program[instructionPointer + 5],
              c == c2, c == counter, d == outerCounter,
              Set([c, x, d]).count == 3 else { return false }
        
        let factor: Int
        switch source {
        case let .value(value): factor = value
        case let .register(register): factor = self[register]
        }
        if case let .register(register) = source, register == c || register == d { return false }
        let count = self[d]
        guard factor > 0, count > 0 else { return false }
        self[x] += factor * count
        self[c] = 0
        self[d] = 0
        instructionPointer += 6
        return true
    }
    
    private subscript(register: BunnyComputerRegister) -> Int {
        get {
            switch register {
            case .a: a
            case .b: b
            case .c: c
            case .d: d
            }
        }
        set {
            switch register {
            case .a: a = newValue
            case .b: b = newValue
            case .c: c = newValue
            case .d: d = newValue
            }
        }
    }
    
    public func execute(program input: [BunnyComputerInstruction], with limit: Int) {
        program = input

        var count = 0
        while !shouldTerminate, instructionPointer < program.count, count < limit {
            let instruction = program[instructionPointer]
            process(instruction: instruction)
            count += 1
        }
    }
    
    public func process(instruction: BunnyComputerInstruction) {
        switch instruction {
        case .copy(let value, let register):
            // cpy x y copies x (either an integer or the value of a register) into register y.
            switch (value, register) {
                
            case (.value, .value): break
                
            case (.register, .value): break
                
            case let (.value(a), .register(b)):
                switch b {
                case .a:
                    self.a = a
                case .b:
                    self.b = a
                case .c:
                    self.c = a
                case .d:
                    self.d = a
                }
                
            case let (.register(a), .register(b)):
                var value = 0
                switch a {
                case .a:
                    value = self.a
                case .b:
                    value = self.b
                case .c:
                    value = self.c
                case .d:
                    value = self.d
                }
                
                switch b {
                case .a:
                    self.a = value
                case .b:
                    self.b = value
                case .c:
                    self.c = value
                case .d:
                    self.d = value
                }
            }
            
        case let .increase(register):
            // inc x increases the value of register x by one.
            switch register {
            case let .register(a):
                switch a {
                case .a:
                    self.a += 1
                case .b:
                    self.b += 1
                case .c:
                    self.c += 1
                case .d:
                    self.d += 1
                }
                
            case .value:
                break
            }
            
        case let .decrease(register):
            // dec x decreases the value of register x by one.
            switch register {
            case let .register(a):
                switch a {
                case .a:
                    self.a -= 1
                case .b:
                    self.b -= 1
                case .c:
                    self.c -= 1
                case .d:
                    self.d -= 1
                }
                
            case .value:
                break
            }
            
        case let .jump(a, b):
            // jnz x y jumps to an instruction y away (positive means forward; negative means backward), but only if x is not zero.
            var value1 = 0
            var value2 = 0

            switch a {
            case let .register(register):
                switch register {
                case .a:
                    value1 = self.a
                case .b:
                    value1 = self.b
                case .c:
                    value1 = self.c
                case .d:
                    value1 = self.d
                }
                
            case let .value(v):
                value1 = v
            }
            
            switch b {
            case let .register(register):
                switch register {
                case .a:
                    value2 = self.a
                case .b:
                    value2 = self.b
                case .c:
                    value2 = self.c
                case .d:
                    value2 = self.d
                }
                
            case let .value(v):
                value2 = v
            }
            
            if value1 != 0 {
                self.instructionPointer += value2
                return
            }
            
        case let .toggle(v):
            var value = instructionPointer
            switch v {
            case let .register(register):
                switch register {
                case .a:
                    value += self.a
                case .b:
                    value += self.b
                case .c:
                    value += self.c
                case .d:
                    value += self.d
                }
                
            case .value:
                break
            }
            
            if (0..<program.count).contains(value) {
                let instruction = program[value]
                switch instruction {
                case let .increase(v):
                    program[value] = .decrease(v)
                    
                case let .decrease(v):
                    program[value] = .increase(v)
                    
                case let .toggle(v):
                    program[value] = .increase(v)
                    
                case let .copy(v1, v2):
                    program[value] = .jump(v1, v2)
                    
                case let .jump(v1, v2):
                    program[value] = .copy(v1, v2)
                    
                case .output:
                    break
                }
            }
            
        case let .output(v):
            var value = 0
            switch v {
            case let .register(register):
                switch register {
                case .a:
                    value = self.a
                case .b:
                    value = self.b
                case .c:
                    value = self.c
                case .d:
                    value = self.d
                }
                
            case let .value(v2):
                value = v2
            }

            if let outputTo, !outputTo(value) {
                shouldTerminate = true
            }
        }
        
        instructionPointer += 1
    }
}

public enum BunnyComputerRegister: String {
    case a, b, c, d
}

public enum BunnyComputerInstructionValue {
    case value(Int)
    case register(BunnyComputerRegister)
    
    public init?(rawValue: String) {
        if let value = Int(rawValue) {
            self = .value(value)
        } else if let register = BunnyComputerRegister(rawValue: rawValue) {
            self = .register(register)
        } else {
            return nil
        }
    }
}

public enum BunnyComputerInstruction {
    case copy(BunnyComputerInstructionValue, BunnyComputerInstructionValue)
    case increase(BunnyComputerInstructionValue)
    case decrease(BunnyComputerInstructionValue)
    case jump(BunnyComputerInstructionValue, BunnyComputerInstructionValue)
    case toggle(BunnyComputerInstructionValue)
    case output(BunnyComputerInstructionValue)
    
    public init(_ value: String) {
        self.init(rawValue: value)!
    }
    
    public init?(rawValue: String) {
        let parts = rawValue.split(separator: " ")
        
        switch parts[0] {
        case "cpy": self = .copy(BunnyComputerInstructionValue(rawValue: String(parts[1]))!, BunnyComputerInstructionValue(rawValue: String(parts[2]))!)
        case "inc": self = .increase(BunnyComputerInstructionValue(rawValue: String(parts[1]))!)
        case "dec": self = .decrease(BunnyComputerInstructionValue(rawValue: String(parts[1]))!)
        case "jnz": self = .jump(BunnyComputerInstructionValue(rawValue: String(parts[1]))!, BunnyComputerInstructionValue(rawValue: String(parts[2]))!)
        case "tgl": self = .toggle(BunnyComputerInstructionValue(rawValue: String(parts[1]))!)
        case "out": self = .output( BunnyComputerInstructionValue(rawValue: String(parts[1]))!)
        default: return nil
        }
    }
}
