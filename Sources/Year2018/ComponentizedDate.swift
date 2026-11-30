import Foundation

/// A `Date` together with its calendar components, so callers can read the minute of the hour
/// (needed by the Day 4 guard schedule) without repeating the calendar lookup.
public struct ComponentizedDate {
    public let date: Date
    public let year: Int
    public let month: Int
    public let day: Int
    public let hours: Int
    public let minutes: Int

    public init(_ date: Date) {
        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        self.date = date
        self.year = components.year ?? 0
        self.month = components.month ?? 0
        self.day = components.day ?? 0
        self.hours = components.hour ?? 0
        self.minutes = components.minute ?? 0
    }
}
