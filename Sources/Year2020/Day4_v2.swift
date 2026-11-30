import Foundation

/// Day 4 (alternative): Passport Processing using regular expressions.
///
/// The same puzzle as ``Day4``, solved by describing each valid `key:value` field as a regular
/// expression instead of parsing it. Three strategies are kept so their speed can be compared:
/// - ``validate2(input:)`` parses into a dictionary and reuses ``Day4``'s rules,
/// - ``validate3(input:regexes:)`` requires every per-field expression to match the passport,
/// - ``validate4(input:regex:)`` counts matches of one combined expression (seven means valid).
public struct Day4_v2 {
    public init() {}

    /// One expression per required field; a passport is valid when all seven match.
    public static var regexes: [NSRegularExpression] {
        [pidRegex, byrRegex, iyrRegex, hgtRegex, hclRegex, eclRegex, eyrRegex]
    }

    public static let pidRegex = try! NSRegularExpression(pattern: #"\bpid:[0-9]{9}\b"#, options: .caseInsensitive)
    public static let byrRegex = try! NSRegularExpression(pattern: #"\bbyr:(19[2-9][0-9]|200[0-2])"#, options: .caseInsensitive)
    public static let iyrRegex = try! NSRegularExpression(pattern: #"\biyr:(201[0-9]|2020)"#, options: .caseInsensitive)
    public static let hgtRegex = try! NSRegularExpression(
        pattern: #"\bhgt:((59|6[0-9]|7[0-6])in|(1[5-8][0-9]|19[0-3])cm)"#, options: .caseInsensitive)
    public static let hclRegex = try! NSRegularExpression(pattern: #"\bhcl:#[0-9a-f]{6}"#, options: .caseInsensitive)
    public static let eclRegex = try! NSRegularExpression(
        pattern: #"\becl:(amb|blu|brn|gry|grn|hzl|oth)"#, options: .caseInsensitive)
    public static let eyrRegex = try! NSRegularExpression(pattern: #"\beyr:(202[0-9]|2030)"#, options: .caseInsensitive)

    /// All seven field expressions joined with `|`: counting its matches in a passport gives the
    /// number of valid fields, so exactly seven means the passport is valid (part 2).
    public static let masterRegex = try! NSRegularExpression(
        pattern: #"\bpid:[0-9]{9}\b|\bbyr:(19[2-9][0-9]|200[0-2])|\biyr:(201[0-9]|2020)|"#
            + #"\bhgt:((59|6[0-9]|7[0-6])in|(1[5-8][0-9]|19[0-3])cm)|\bhcl:#[0-9a-f]{6}|"#
            + #"\becl:(amb|blu|brn|gry|grn|hzl|oth)|\beyr:(202[0-9]|2030)"#,
        options: .caseInsensitive)

    /// Matches just the presence of each of the seven required keys (part 1).
    public static let part1Regex = try! NSRegularExpression(
        pattern: #"\b(pid|byr|iyr|hgt|hcl|ecl|eyr):"#, options: .caseInsensitive)

    /// Counts valid passports by parsing each into a dictionary and applying ``Day4``'s rules.
    public func validate2(input: [String]) -> Int {
        passports(in: input).count { validatePassport(passport: $0) }
    }

    /// Counts passports for which every expression in `regexes` finds a match.
    public func validate3(input: [String], regexes: [NSRegularExpression]) -> Int {
        passports(in: input).count { validatePassport2(passport: $0, regexes: regexes) }
    }

    /// Counts passports in which `regex` matches exactly seven times.
    public func validate4(input: [String], regex: NSRegularExpression) -> Int {
        passports(in: input).count { validatePassport3(passport: $0, regex: regex) }
    }

    /// Validates one passport (all of its fields on a single line) with ``Day4``'s parsing rules.
    public func validatePassport(passport: String) -> Bool {
        var fields = [String: String]()
        for token in passport.split(whereSeparator: \.isWhitespace) {
            let parts = token.split(separator: ":")
            if parts.count == 2 {
                fields[String(parts[0])] = String(parts[1])
            }
        }
        return Day4.validate(fields, ["byr", "iyr", "eyr", "hgt", "hcl", "ecl", "pid"])
    }

    /// Whether every expression finds at least one match in the passport.
    public func validatePassport2(passport: String, regexes: [NSRegularExpression]) -> Bool {
        let range = NSRange(location: 0, length: passport.utf16.count)
        return regexes.allSatisfy { $0.firstMatch(in: passport, options: [], range: range) != nil }
    }

    /// Whether `regex` matches exactly seven times (one per required field).
    public func validatePassport3(passport: String, regex: NSRegularExpression) -> Bool {
        let range = NSRange(location: 0, length: passport.utf16.count)
        return regex.numberOfMatches(in: passport, options: [], range: range) == 7
    }

    /// Joins each blank-line separated group of lines into one space-separated passport string.
    private func passports(in input: [String]) -> [String] {
        input
            .split(whereSeparator: \.isEmpty)
            .map { $0.joined(separator: " ") }
    }
}
