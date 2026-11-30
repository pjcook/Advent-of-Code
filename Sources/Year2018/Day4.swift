import Foundation
import StandardLibraries

/// Day 4: Repose Record.
///
/// A log of time-stamped events records guards starting shifts and falling asleep or waking
/// during the midnight hour. The puzzle asks which guard sleeps most (part 1) and which guard is
/// most often asleep at the same minute (part 2); either way the answer is the guard ID times
/// that guard's sleepiest minute.
///
/// This file supplies the building blocks (parsing a log line, a guard's sleep spells, and the
/// per-minute tally); the tests assemble them after sorting the lines chronologically.

/// One parsed line of the log, e.g. `[1518-11-01 00:05] falls asleep`.
public struct ReposeLineData {
    /// What happened at that moment.
    public enum LineDataType: Equatable {
        case beginShift(Int)
        case awake
        case asleep

        /// The guard ID for `beginShift`, otherwise -1.
        public var id: Int {
            switch self {
            case .beginShift(let id): return id
            default: return -1
            }
        }
    }

    private static let regex = try! RegularExpression(
        pattern: #"^\[(\d+)-(\d+)-(\d+) (\d+):(\d+)\] (.+)$"#
    )

    public let date: ComponentizedDate
    public let content: String
    public let dataType: LineDataType

    /// The minute of the hour, the only part of the time that matters for sleep tallies.
    public var minutes: Int {
        date.minutes
    }

    /// Parses a log line.
    ///
    /// - Throws: `Errors.dateContersionFailed` if the timestamp is not a valid date, or
    ///   `Errors.invalidReposeLineDataType` if the line is not a recognised event.
    public init(_ input: String) throws {
        guard let match = try? Self.regex.match(input) else {
            throw Errors.invalidReposeLineDataType
        }

        let numbers = try (0..<5).map { try match.integer(at: $0) }
        let components = DateComponents(
            year: numbers[0], month: numbers[1], day: numbers[2], hour: numbers[3], minute: numbers[4]
        )
        guard let date = Calendar.current.date(from: components) else { throw Errors.dateContersionFailed }

        self.date = ComponentizedDate(date)
        content = try match.string(at: 5)

        let elements = content.split(separator: " ")
        switch elements.first?.lowercased() {
        case "guard":
            guard elements.count > 1, let guardID = Int(elements[1].dropFirst()) else {
                throw Errors.invalidReposeLineDataType
            }
            dataType = .beginShift(guardID)
        case "falls": dataType = .asleep
        case "wakes": dataType = .awake
        default: throw Errors.invalidReposeLineDataType
        }
    }
}

extension ReposeLineData: CustomStringConvertible {
    public var description: String {
        let timestamp = date.date.formatted(
            .verbatim(
                "\(year: .padded(4))-\(month: .twoDigits)-\(day: .twoDigits) \(hour: .twoDigits(clock: .twentyFourHour, hourCycle: .zeroBased)):\(minute: .twoDigits)",
                timeZone: .current,
                calendar: .current
            )
        )
        return "\(timestamp) \(dataType)"
    }
}

extension ReposeLineData.LineDataType: CustomStringConvertible {
    public var description: String {
        switch self {
        case .asleep: return "asleep"
        case .awake: return "awake"
        case .beginShift(let id): return "guard #\(id)"
        }
    }
}

/// A guard and every spell of sleep recorded for them.
public struct Guard {
    public let id: Int
    public var sleepTimes: [SleepTime]

    public init(id: Int, sleepTimes: [SleepTime]) {
        self.id = id
        self.sleepTimes = sleepTimes
    }

    /// Total minutes asleep (part 1 picks the guard with the largest value).
    public var totalSleep: Int {
        sleepTimes.reduce(0) { $0 + ($1.end.minutes - $1.start.minutes) }
    }

    /// The minute (0-59) this guard was asleep most often, and how many times they were asleep
    /// in it (part 2 picks the guard with the largest count).
    ///
    /// Every sleep spell adds one to each minute it covers; the end minute is when the guard
    /// wakes, so it is excluded. Ties go to the earliest minute.
    public var sleepiestMinute: (Int, Int) {
        var minutes = Array(repeating: 0, count: 60)

        for sleepTime in sleepTimes {
            for minute in sleepTime.start.minutes..<sleepTime.end.minutes {
                minutes[minute] += 1
            }
        }

        var index = 0
        for (minute, count) in minutes.enumerated() where count > minutes[index] {
            index = minute
        }

        return (index, minutes[index])
    }
}

/// A single spell of sleep, from falling asleep to waking up.
public struct SleepTime {
    public let start: ComponentizedDate
    public let end: ComponentizedDate

    public init(start: ComponentizedDate, end: ComponentizedDate) {
        self.start = start
        self.end = end
    }
}

/// Draws the guard's sleep as the puzzle does: one row per day, `#` for asleep and `.` for awake.
extension Guard: CustomStringConvertible {
    public var description: String {
        var output = ""
        var currentMonth = 0
        var currentDay = 0
        var lastMinute = 0

        for sleepTime in sleepTimes {
            let start = sleepTime.start
            if currentDay == 0 || currentMonth != start.month || currentDay != start.day {
                output += String(repeating: ".", count: 60 - lastMinute) + "\n"
                currentMonth = start.month
                currentDay = start.day
                output += "\(currentMonth)-\(currentDay) "
                lastMinute = 0
            }

            output += String(repeating: ".", count: start.minutes - lastMinute)
            output += String(repeating: "#", count: sleepTime.end.minutes - start.minutes)
            lastMinute = sleepTime.end.minutes
        }

        output += String(repeating: ".", count: 60 - lastMinute) + "\n"
        return output
    }
}
