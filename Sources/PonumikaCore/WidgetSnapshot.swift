import Foundation

/// The few numbers a widget or complication shows. The app writes it into the
/// shared App Group folder; widgets only read it. It is derived data: losing
/// it loses nothing, the next change rewrites it.
public struct WidgetSnapshot: Sendable, Equatable, Codable {
    public var generatedAt: Date
    /// Whole minutes of runs over the last seven days.
    public var weekMinutes: Int
    /// Consecutive days with a run, ending today (see `HistorySummary.streak`).
    public var streak: Int
    public var nextTitle: String?
    public var nextActivityID: String?
    public var nextStart: Date?

    public init(generatedAt: Date, weekMinutes: Int = 0, streak: Int = 0,
                nextTitle: String? = nil, nextActivityID: String? = nil, nextStart: Date? = nil) {
        self.generatedAt = generatedAt; self.weekMinutes = weekMinutes; self.streak = streak
        self.nextTitle = nextTitle; self.nextActivityID = nextActivityID; self.nextStart = nextStart
    }

    public static let appGroup = "group.guru.parso.ponumika"
    public static let fileName = "widget-snapshot.json"

    public static func empty(now: Date) -> WidgetSnapshot { WidgetSnapshot(generatedAt: now) }

    /// This snapshot with the run numbers recomputed from `records`.
    public func updating(records: [RunRecord], now: Date, calendar: Calendar) -> WidgetSnapshot {
        var copy = self
        copy.generatedAt = now
        guard let today = ISODay(date: now, calendar: calendar) else { return copy }
        let summary = HistorySummary(records: records, calendar: calendar)
        copy.weekMinutes = summary.weekMinutes(today: today)
        copy.streak = summary.streak(today: today)
        return copy
    }

    /// This snapshot with the next scheduled event recomputed from `events`
    /// (looking up to 30 days ahead; nil fields when nothing is scheduled).
    public func updating(events: [CalendarEvent], now: Date, calendar: Calendar) -> WidgetSnapshot {
        var copy = self
        copy.generatedAt = now
        copy.nextTitle = nil; copy.nextActivityID = nil; copy.nextStart = nil
        guard let today = ISODay(date: now, calendar: calendar) else { return copy }
        let c = calendar.dateComponents([.hour, .minute], from: now)
        let nowMinute = (c.hour ?? 0) * 60 + (c.minute ?? 0)
        guard let next = ReminderPlan.upcoming(events: events, today: today, nowMinute: nowMinute, limit: 1).first,
              let start = calendar.date(from: DateComponents(
                year: next.day.year, month: next.day.month, day: next.day.day,
                hour: next.minuteOfDay / 60, minute: next.minuteOfDay % 60)) else { return copy }
        copy.nextTitle = next.title
        copy.nextActivityID = next.activityID
        copy.nextStart = start
        return copy
    }

    public func encoded() throws -> Data {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.sortedKeys]
        return try encoder.encode(self)
    }

    public static func decode(_ data: Data) -> WidgetSnapshot? {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try? decoder.decode(WidgetSnapshot.self, from: data)
    }
}
