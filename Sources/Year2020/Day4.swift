/// Day 4: Passport Processing.
///
/// Passports are written as blocks of `key:value` fields separated by blank lines. Part 1 counts
/// passports that contain all required fields (`cid` is optional); part 2 additionally requires
/// each field's value to satisfy its own rule (see ``validate(field:value:)``).
///
/// `validate(input:requiredFields:validate:)` does the grouping and counting once, and the
/// part-specific rule is passed in as a closure: ``validateBasic(_:_:)`` for part 1 and
/// ``validate(_:_:)`` for part 2.
public struct Day4 {
    public init() {}

    /// Counts the passports in `input` that the `validate` closure accepts.
    ///
    /// A blank line ends one passport and starts the next, so the lines are split on blank lines
    /// and each group's `key:value` tokens are collected into a dictionary.
    ///
    /// - Parameters:
    ///   - requiredFields: the fields every valid passport must have.
    ///   - validate: the rule for one passport's fields, given the required field names.
    public func validate(
        input: [String],
        requiredFields: [String] = ["byr", "iyr", "eyr", "hgt", "hcl", "ecl", "pid"],
        validate: ([String: String], [String]) -> Bool
    ) -> Int {
        input
            .split(whereSeparator: \.isEmpty)
            .map(Self.fields)
            .count { validate($0, requiredFields) }
    }

    /// Collects the `key:value` tokens of one passport's lines into a dictionary.
    private static func fields(in lines: ArraySlice<String>) -> [String: String] {
        var fields = [String: String]()
        for token in lines.flatMap({ $0.split(separator: " ") }) {
            let parts = token.split(separator: ":")
            if parts.count == 2 {
                fields[String(parts[0])] = String(parts[1])
            }
        }
        return fields
    }

    /// Part 1 rule: every required field is present, whatever its value.
    public static func validateBasic(_ dict: [String: String], _ requiredFields: [String]) -> Bool {
        requiredFields.allSatisfy { dict[$0] != nil }
    }

    /// Part 2 rule: every required field is present and its value passes ``validate(field:value:)``.
    public static func validate(_ dict: [String: String], _ requiredFields: [String]) -> Bool {
        requiredFields.allSatisfy { field in
            dict[field].map { validate(field: field, value: $0) } ?? false
        }
    }

    /// Whether `value` is acceptable for the passport field `field`.
    ///
    /// - `byr`: year 1920-2002. `iyr`: year 2010-2020. `eyr`: year 2020-2030.
    /// - `hgt`: a number followed by `cm` (150-193) or `in` (59-76).
    /// - `hcl`: `#` followed by exactly six hexadecimal digits.
    /// - `ecl`: one of `amb blu brn gry grn hzl oth`.
    /// - `pid`: a nine-digit number, leading zeros allowed.
    ///
    /// Unknown fields (such as `cid`) are never valid here.
    public static func validate(field: String, value: String) -> Bool {
        switch field {
        case "byr": return Int(value).map { (1920...2002).contains($0) } ?? false
        case "iyr": return Int(value).map { (2010...2020).contains($0) } ?? false
        case "eyr": return Int(value).map { (2020...2030).contains($0) } ?? false
        case "hgt":
            if value.hasSuffix("in") {
                return Int(value.dropLast(2)).map { (59...76).contains($0) } ?? false
            } else if value.hasSuffix("cm") {
                return Int(value.dropLast(2)).map { (150...193).contains($0) } ?? false
            }
            return false
        case "hcl":
            guard value.hasPrefix("#") else { return false }
            let digits = value.dropFirst()
            return digits.count == 6 && digits.allSatisfy(\.isHexDigit)
        case "ecl":
            return ["amb", "blu", "brn", "gry", "grn", "hzl", "oth"].contains(value)
        case "pid":
            return value.count == 9 && Int(value) != nil
        default:
            return false
        }
    }
}
