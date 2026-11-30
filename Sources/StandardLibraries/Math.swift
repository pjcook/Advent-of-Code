import Foundation

/// Converts an angle in radians to degrees.
///
/// ```swift
/// radiansToDegrees(.pi)   // 180.0
/// ```
public func radiansToDegrees(_ number: Double) -> Double {
    return number * 180 / .pi
}

/// Converts an angle in degrees to radians.
///
/// ```swift
/// degreesToRadians(180)   // Double.pi
/// ```
public func degreesToRadians(_ number: Double) -> Double {
    return number * .pi / 180
}

extension Double {
    /// The modulo of `self` by `value`, with the result taking the sign of `value`.
    ///
    /// Unlike `truncatingRemainder(dividingBy:)`, a negative `self` still gives a positive
    /// result when `value` is positive, which is what you want for wrapping around a ring.
    ///
    /// ```swift
    /// (-1.0).mod(3)   // 2.0
    /// (7.0).mod(3)    // 1.0
    /// ```
    public func mod(_ value: Double) -> Double {
        self - floor(self / value) * value
    }
}

extension Decimal {
    /// The remainder of dividing `self` by `value`, using whole-number division that rounds down.
    ///
    /// Intended for non-negative values, where it matches the usual `%` operator. Use it when
    /// `Double` precision isn't enough.
    ///
    /// ```swift
    /// Decimal(10).mod(3)   // 1
    /// ```
    public func mod(_ value: Decimal) -> Decimal {
        var d = self / value
        var f: Decimal = 0
        NSDecimalRound(&f, &d, 0, .down)
        return self - value * f
    }

    /// The value with everything after `dp` decimal places removed (rounded down, not to nearest).
    ///
    /// ```swift
    /// Decimal(string: "3.789")!.round(to: 2)   // 3.78
    /// ```
    public func round(to dp: Int) -> Decimal {
        var f: Decimal = 0
        var d = self
        NSDecimalRound(&f, &d, dp, .down)
        return f
    }
}

/// Raises `base` to an integer `power` using exponentiation by squaring.
///
/// Unlike Foundation's `pow`, this stays in integer arithmetic so there is no loss of precision.
/// Overflow traps as usual. `power` must not be negative.
///
/// ```swift
/// pow(2, 10)   // 1024
/// pow(7, 0)    // 1
/// ```
public func pow<T: BinaryInteger>(_ base: T, _ power: T) -> T {
    func expBySq(_ y: T, _ x: T, _ n: T) -> T {
        precondition(n >= 0)
        if n == 0 {
            return y
        } else if n == 1 {
            return y * x
        } else if n.isMultiple(of: 2) {
            return expBySq(y, x * x, n / 2)
        } else { // n is odd
            return expBySq(y * x, x * x, (n - 1) / 2)
        }
    }

    return expBySq(1, base, power)
}

/// The lowest common multiple of two numbers, or `0` if either is zero.
///
/// ```swift
/// lowestCommonMultiple(4, 6)   // 12
/// ```
public func lowestCommonMultiple(_ x: Int, _ y: Int) -> Int {
    guard x != 0 && y != 0 else { return 0 }
    return abs(x / greatestCommonDivisor(x, y) * y)
}

/// The lowest common multiple of every value in `values`.
///
/// This is the number of steps after which several independent cycles line up again. An empty
/// array returns `1`.
///
/// ```swift
/// lowestCommonMultiple([3, 5, 7])   // 105
/// ```
public func lowestCommonMultiple(_ values: [Int]) -> Int {
    values.reduce(1) { lowestCommonMultiple($0, $1) }
}

/// The greatest common divisor of two numbers, using Euclid's algorithm.
///
/// The result is never negative, and `greatestCommonDivisor(0, n)` is `abs(n)`.
///
/// ```swift
/// greatestCommonDivisor(12, 18)   // 6
/// ```
public func greatestCommonDivisor(_ x: Int, _ y: Int) -> Int {
    var a = x
    var b = y

    while b != 0 {
        (a, b) = (b, a % b)
    }

    return abs(a)
}

/// `base` raised to `exponent`, modulo `modulus`, without ever forming the huge intermediate power.
///
/// Uses square-and-multiply, so it takes about `log2(exponent)` steps. That makes enormous exponents
/// (such as "repeat this shuffle 101741582076661 times") instantly computable. The result is always
/// in `0..<modulus`, even for a negative `base`.
///
/// Intermediate products are `Int`, so `modulus` must be small enough that `(modulus - 1)²` fits in
/// 64 bits (below about 3 billion); larger moduli trap on overflow.
///
/// ```swift
/// powerMod(4, 13, 497)    // 445
/// powerMod(2, 10, 1000)   // 24
/// ```
///
/// - Parameters:
///   - base: The number to raise.
///   - exponent: The power, which must not be negative.
///   - modulus: The modulus, which must be positive.
public func powerMod(_ base: Int, _ exponent: Int, _ modulus: Int) -> Int {
    precondition(exponent >= 0, "exponent must not be negative")
    precondition(modulus > 0, "modulus must be positive")

    var result = 1 % modulus
    var square = ((base % modulus) + modulus) % modulus
    var remaining = exponent

    while remaining > 0 {
        if remaining & 1 == 1 {
            result = result * square % modulus
        }
        square = square * square % modulus
        remaining >>= 1
    }
    return result
}
