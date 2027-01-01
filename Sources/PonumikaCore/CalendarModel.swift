import Foundation

/// A calendar day with no time zone: "2026-12-28". Scheduling is about days on
/// the wall calendar, so a trip across time zones never moves an event.
public struct ISODay: Sendable, Equatable, Hashable, Comparable, Codable, CustomStringConvertible {
    public let year: Int, month: Int, day: Int

    public init?(year: Int, month: Int, day: Int) {
        guard (1...12).contains(month), day >= 1, day <= ISODay.daysIn(year: year, month: month) else { return nil }
        self.year = year; self.month = month; self.day = day
    }

    /// Parses "yyyy-MM-dd" strictly.
    public init?(_ text: String) {
        let parts = text.split(separator: "-", omittingEmptySubsequences: false)
        guard parts.count == 3, parts[0].count == 4, parts[1].count == 2, parts[2].count == 2,
              let y = Int(parts[0]), let m = Int(parts[1]), let d = Int(parts[2]) else { return nil }
        self.init(year: y, month: m, day: d)
    }

    public var description: String {
        func pad(_ n: Int, _ w: Int) -> String { String(repeating: "0", count: max(0, w - String(n).count)) + String(n) }
        return pad(year, 4) + "-" + pad(month, 2) + "-" + pad(day, 2)
    }

    public static func < (a: ISODay, b: ISODay) -> Bool { (a.year, a.month, a.day) < (b.year, b.month, b.day) }

    static func isLeap(_ y: Int) -> Bool { (y % 4 == 0 && y % 100 != 0) || y % 400 == 0 }
    static func daysIn(year: Int, month: Int) -> Int {
        switch month {
        case 2: return isLeap(year) ? 29 : 28
        case 4, 6, 9, 11: return 30
        default: return 31
        }
    }

    /// Day of the week with Sunday = 0, as the prototype's `getDay()`.
    public var weekday: Int {
        // Sakamoto's method.
        let t = [0, 3, 2, 5, 0, 3, 5, 1, 4, 6, 2, 4]
        let y = month < 3 ? year - 1 : year
        return (y + y / 4 - y / 100 + y / 400 + t[month - 1] + day) % 7
    }

    public func adding(days n: Int) -> ISODay {
        var y = year, m = month, d = day + n
        while d > ISODay.daysIn(year: y, month: m) {
            d -= ISODay.daysIn(year: y, month: m)
            m += 1
            if m > 12 { m = 1; y += 1 }
        }
        while d < 1 {
            m -= 1
            if m < 1 { m = 12; y -= 1 }
            d += ISODay.daysIn(year: y, month: m)
        }
        return ISODay(year: y, month: m, day: d)!
    }

    public var firstOfMonth: ISODay { adding(days: 1 - day) }

    /// This month's days under Monday to Sunday, with empty places before the first.
    public var monthGrid: [ISODay?] {
        let first = firstOfMonth
        let empty = [ISODay?](repeating: nil, count: (first.weekday + 6) % 7)
        return empty + (0..<ISODay.daysIn(year: year, month: month)).map { first.adding(days: $0) }
    }
}

public enum Repeat: String, Sendable, Equatable, Codable {
    case once, daily, weekly
}

/// A scheduled activity. Mirrors the prototype's `S.cal` entries.
public struct CalendarEvent: Sendable, Equatable, Codable, Identifiable {
    public var id: String
    public var activityID: String
    public var title: String
    /// "HH:mm", 24 hour.
    public var time: String
    public var minutes: Int
    public var repeatRule: Repeat
    /// The day of a `.once` event.
    public var date: ISODay?
    /// Weekdays of a `.weekly` event, Sunday = 0.
    public var weekdays: [Int]
    /// A repeating event does not appear before this day.
    public var from: ISODay?
    /// Days where a repeating event was removed for one day only.
    public var skipped: [ISODay]
    public var note: String

    public init(id: String, activityID: String, title: String = "", time: String, minutes: Int,
                repeatRule: Repeat, date: ISODay? = nil, weekdays: [Int] = [], from: ISODay? = nil,
                skipped: [ISODay] = [], note: String = "") {
        self.id = id; self.activityID = activityID; self.title = title; self.time = time
        self.minutes = minutes; self.repeatRule = repeatRule; self.date = date
        self.weekdays = weekdays; self.from = from; self.skipped = skipped; self.note = note
    }

    /// Does this event happen on `day`? (prototype `calOn`)
    public func occurs(on day: ISODay) -> Bool {
        if skipped.contains(day) { return false }
        switch repeatRule {
        case .once: return date == day
        case .daily: return from.map { day >= $0 } ?? true
        case .weekly:
            if let from, day < from { return false }
            return weekdays.contains(day.weekday)
        }
    }

    /// Minutes after midnight, or nil when `time` is not "HH:mm".
    public var minuteOfDay: Int? {
        let p = time.split(separator: ":")
        guard p.count == 2, p[0].count == 2, p[1].count == 2,
              let h = Int(p[0]), let m = Int(p[1]), (0..<24).contains(h), (0..<60).contains(m) else { return nil }
        return h * 60 + m
    }
}

public enum CalendarPlan {
    /// The day's events, earliest first; equal times keep their stored order;
    /// an event with an unreadable time sorts last.
    public static func events(on day: ISODay, in all: [CalendarEvent]) -> [CalendarEvent] {
        all.enumerated()
            .filter { $0.element.occurs(on: day) }
            .sorted { a, b in
                let ta = a.element.minuteOfDay ?? Int.max, tb = b.element.minuteOfDay ?? Int.max
                return ta != tb ? ta < tb : a.offset < b.offset
            }
            .map(\.element)
    }

    /// Whether each day of the month has at least one event, for the month dots.
    public static func busyDays(year: Int, month: Int, in all: [CalendarEvent]) -> Set<Int> {
        guard (1...12).contains(month) else { return [] }
        var out = Set<Int>()
        for d in 1...ISODay.daysIn(year: year, month: month) {
            if let day = ISODay(year: year, month: month, day: d), all.contains(where: { $0.occurs(on: day) }) {
                out.insert(d)
            }
        }
        return out
    }

    /// Delete one day of a repeating event, or all of a one-off. Never touches
    /// anything else: removing a day does not remove the series (hard rule 1).
    public static func removing(day: ISODay, eventID: String, from all: [CalendarEvent]) -> [CalendarEvent] {
        all.compactMap { e in
            guard e.id == eventID else { return e }
            if e.repeatRule == .once { return nil }
            var copy = e
            if !copy.skipped.contains(day) { copy.skipped.append(day) }
            return copy
        }
    }
}
