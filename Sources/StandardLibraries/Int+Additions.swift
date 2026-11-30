import Foundation

public extension Int {
    /// The value written in base 2 with no padding.
    ///
    /// ```swift
    /// 10.binary   // "1010"
    /// ```
    var binary: String {
        String(self, radix: 2)
    }

    /// The value written in base 2, left-padded to at least `padLength` characters.
    ///
    /// If the binary representation is already longer than `padLength` it is returned unchanged.
    ///
    /// ```swift
    /// 5.binary(padLength: 8)                 // "00000101"
    /// 5.binary(padLength: 8, with: " ")      // "     101"
    /// ```
    func binary(padLength: Int, with character: Character = "0") -> String {
        binary.padded(to: padLength, with: character)
    }

    /// The value written in base 10, left-padded to at least `length` characters.
    ///
    /// ```swift
    /// 7.padToString(length: 3)   // "007"
    /// ```
    func padToString(length: Int, with character: Character = "0") -> String {
        String(self).padded(to: length, with: character)
    }

    /// Whether the value is a prime number. Values below 2 are not prime.
    ///
    /// Uses trial division by odd numbers up to the square root, so it is fine for the
    /// values found in puzzle inputs but slow for very large primes.
    ///
    /// ```swift
    /// 13.isPrime   // true
    /// 15.isPrime   // false
    /// ```
    var isPrime: Bool {
        guard self >= 2     else { return false }
        guard self != 2     else { return true  }
        guard self % 2 != 0 else { return false }
        return !stride(from: 3, through: Int(sqrt(Double(self))), by: 2).contains { self % $0 == 0 }
    }

    /// The number of decimal digits in a non-negative value.
    ///
    /// Returns `-1` for negative values and for values with more than 18 digits.
    ///
    /// ```swift
    /// 0.length      // 1
    /// 12345.length  // 5
    /// (-5).length   // -1
    /// ```
    var length: Int {
        guard self >= 0 else { return -1 }
        var remaining = self
        var digits = 1
        while remaining >= 10 {
            remaining /= 10
            digits += 1
        }
        return digits <= 18 ? digits : -1
    }

    /// Whether the value is divisible by two. Zero is even.
    var isEven: Bool {
        self % 2 == 0
    }

    /// Whether the value is not divisible by two. Works for negative values too.
    var isOdd: Bool {
        self % 2 != 0
    }
}

private extension String {
    /// Left-pads to `length` characters; returns `self` unchanged if it is already that long.
    func padded(to length: Int, with character: Character) -> String {
        String(repeating: character, count: Swift.max(0, length - count)) + self
    }
}

/// The greatest common divisor of two numbers.
///
/// Equivalent to ``greatestCommonDivisor(_:_:)``.
public func findGCD(_ num1: Int, _ num2: Int) -> Int {
    greatestCommonDivisor(num1, num2)
}

/// The lowest common multiple of two numbers.
///
/// Equivalent to ``lowestCommonMultiple(_:_:)``.
public func findLCM(n1: Int, n2: Int) -> Int {
    lowestCommonMultiple(n1, n2)
}
