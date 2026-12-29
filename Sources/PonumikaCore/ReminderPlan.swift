import Foundation

/// One notification to schedule: an event on one day at one time.
public struct Reminder: Sendable, Equatable, Identifiable {
    public let eventID: String
    public let activityID: String
    public let title: String
    public let day: ISODay
    /// Minutes after midnight.
    public let minuteOfDay: Int

    /// Stable, so rescheduling replaces rather than duplicates.
    public var id: String { "\(eventID)|\(day)" }
}

public enum ReminderPlan {
    /// iOS keeps at most 64 pending local notifications; stay under it.
    public static let defaultLimit = 60

    /// The next reminders, earliest first, from `now` on (a reminder at exactly
    /// `now` has already passed). Looks `horizonDays` ahead and stops at `limit`.
    public static func upcoming(events: [CalendarEvent], today: ISODay, nowMinute: Int,
                                horizonDays: Int = 30, limit: Int = defaultLimit) -> [Reminder] {
        guard limit > 0, horizonDays >= 0 else { return [] }
        var out: [Reminder] = []
        for offset in 0...horizonDays {
            let day = today.adding(days: offset)
            for e in CalendarPlan.events(on: day, in: events) {
                guard let minute = e.minuteOfDay else { continue }
                if offset == 0 && minute <= nowMinute { continue }
                let name = e.title.isEmpty ? (ActivityCatalog.entry(id: e.activityID)?.name ?? e.activityID) : e.title
                out.append(Reminder(eventID: e.id, activityID: e.activityID, title: name, day: day, minuteOfDay: minute))
                if out.count == limit { return out }
            }
        }
        return out
    }
}
