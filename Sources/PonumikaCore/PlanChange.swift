import Foundation

/// One edit to the schedule or to your own activities, made on the Watch. The iPhone holds
/// the plan; the Watch sends edits, never its whole copy, so nothing changed on the iPhone
/// in the meantime is overwritten.
public struct PlanChange: Codable, Equatable, Sendable, Identifiable {
    public enum Kind: Codable, Equatable, Sendable {
        /// `before` is what the Watch showed when the edit began; nil for a new one.
        case saveEvent(before: CalendarEvent?, after: CalendarEvent)
        case skipDay(eventID: String, day: ISODay)
        case deleteEvent(id: String)
        case saveActivity(before: CustomActivity?, after: CustomActivity)
        /// Its scheduled times go with it. Finished sessions stay in history.
        case deleteActivity(id: String)
    }

    public let id: String
    public let kind: Kind

    public init(id: String = UUID().uuidString, kind: Kind) { self.id = id; self.kind = kind }
}

/// The schedule and your own activities together, and the one place that edits them.
/// Applying the same change twice gives the same result as once.
public struct PlanBook: Equatable, Sendable {
    public var events: [CalendarEvent]
    public var activities: [CustomActivity]

    public init(events: [CalendarEvent], activities: [CustomActivity]) {
        self.events = events
        self.activities = activities
    }

    public mutating func apply(_ change: PlanChange) {
        switch change.kind {
        case .saveEvent(let before, let after):
            guard let i = events.firstIndex(where: { $0.id == after.id }) else {
                events.append(after)
                return
            }
            if let before { events[i] = Self.merge(events[i], before, after) }
        case .skipDay(let id, let day):
            guard let i = events.firstIndex(where: { $0.id == id }), events[i].repeatRule != .once,
                  !events[i].skipped.contains(day) else { return }
            events[i].skipped.append(day)
        case .deleteEvent(let id):
            events.removeAll { $0.id == id }
        case .saveActivity(let before, let after):
            guard let i = activities.firstIndex(where: { $0.id == after.id }) else {
                activities.append(after)
                return
            }
            if let before { activities[i] = Self.merge(activities[i], before, after) }
        case .deleteActivity(let id):
            activities.removeAll { $0.id == id }
            events.removeAll { $0.activityID == id }
        }
    }

    public func applying(_ changes: [PlanChange]) -> PlanBook {
        changes.reduce(into: self) { $0.apply($1) }
    }

    /// Only what the edit changed is taken; the rest stays as it is now.
    private static func merge(_ now: CalendarEvent, _ before: CalendarEvent, _ after: CalendarEvent) -> CalendarEvent {
        var out = now
        if after.activityID != before.activityID { out.activityID = after.activityID }
        if after.title != before.title { out.title = after.title }
        if after.time != before.time { out.time = after.time }
        if after.minutes != before.minutes { out.minutes = after.minutes }
        if after.note != before.note { out.note = after.note }
        // When it happens is one decision: rule, day, weekdays and start belong together.
        if (after.repeatRule, after.date, after.weekdays, after.from) != (before.repeatRule, before.date, before.weekdays, before.from) {
            out.repeatRule = after.repeatRule
            out.date = after.date
            out.weekdays = after.weekdays
            out.from = after.from
        }
        out.skipped += after.skipped.filter { !out.skipped.contains($0) }
        return out
    }

    private static func merge(_ now: CustomActivity, _ before: CustomActivity, _ after: CustomActivity) -> CustomActivity {
        var out = now
        if after.name != before.name { out.name = after.name }
        if after.category != before.category { out.category = after.category }
        if after.minutes != before.minutes { out.minutes = after.minutes }
        if after.openEnded != before.openEnded { out.openEnded = after.openEnded }
        if after.figureID != before.figureID { out.figureID = after.figureID }
        return out
    }
}

/// The Watch's side: what the iPhone last sent, plus the edits it has not confirmed.
public struct PlanQueue: Equatable, Sendable {
    public private(set) var waiting: [PlanChange]

    public init(waiting: [PlanChange] = []) { self.waiting = waiting }

    public mutating func add(_ change: PlanChange) { waiting.append(change) }

    /// The iPhone's plan now holds these.
    public mutating func confirm(_ applied: Set<String>) { waiting.removeAll { applied.contains($0.id) } }

    public func book(over sent: PlanBook) -> PlanBook { sent.applying(waiting) }
}

/// The event form, the same rules wherever it is filled in.
public struct EventDraft: Equatable, Sendable {
    public var activityID: String
    public var hour: Int
    public var minute: Int
    public var minutes: Int
    public var repeatRule: Repeat
    public var date: ISODay
    public var weekdays: Set<Int>
    public var note: String
    public let original: CalendarEvent?

    public static let maxNoteLength = 50

    /// A new one: the evening of `day`, as in the prototype.
    public init(day: ISODay, activityID: String = "yoga", minutes: Int? = nil) {
        self.activityID = activityID
        hour = 18
        minute = 0
        self.minutes = minutes ?? Self.usualMinutes(activityID)
        repeatRule = .once
        date = day
        weekdays = [day.weekday]
        note = ""
        original = nil
    }

    public init(_ event: CalendarEvent, on day: ISODay) {
        activityID = event.activityID
        let at = event.minuteOfDay ?? 18 * 60
        hour = at / 60
        minute = at % 60
        minutes = event.minutes
        repeatRule = event.repeatRule
        date = event.date ?? day
        weekdays = event.weekdays.isEmpty ? [day.weekday] : Set(event.weekdays)
        note = event.note
        original = event
    }

    public static func usualMinutes(_ activityID: String) -> Int { activityID == "str" ? 45 : 60 }

    public var canSave: Bool { repeatRule != .weekly || !weekdays.isEmpty }

    public func event(newID: String, today: ISODay) -> CalendarEvent {
        func two(_ n: Int) -> String { n < 10 ? "0\(n)" : "\(n)" }
        let sameActivity = original?.activityID == activityID
        return CalendarEvent(id: original?.id ?? newID, activityID: activityID,
                             title: sameActivity ? original?.title ?? "" : "",
                             time: "\(two(hour)):\(two(minute))", minutes: min(600, max(1, minutes)),
                             repeatRule: repeatRule,
                             date: repeatRule == .once ? date : nil,
                             weekdays: repeatRule == .weekly ? weekdays.sorted() : [],
                             from: repeatRule == .once ? nil : (original?.from ?? min(date, today)),
                             skipped: original?.skipped ?? [],
                             note: String(note.trimmingCharacters(in: .whitespacesAndNewlines).prefix(Self.maxNoteLength)))
    }
}

public extension CalendarEvent {
    /// "Once", "Daily", "Mon, Wed".
    var repeatText: String {
        switch repeatRule {
        case .once: return "Once"
        case .daily: return "Daily"
        case .weekly:
            if Set(weekdays).isSuperset(of: 0..<7) { return "Every day" }
            let names = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
            // Weeks start on Monday, as on the calendar page.
            return weekdays.filter { (0..<7).contains($0) }.sorted { ($0 + 6) % 7 < ($1 + 6) % 7 }
                .map { names[$0] }.joined(separator: ", ")
        }
    }
}
