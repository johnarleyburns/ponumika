import Foundation

public extension ISODay {
    /// The wall-calendar day of `date` in `calendar`'s time zone.
    init?(date: Date, calendar: Calendar) {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        guard let y = c.year, let m = c.month, let d = c.day else { return nil }
        self.init(year: y, month: m, day: d)
    }
}

/// Heart rate over an activity, in beats per minute.
public struct HeartSummary: Codable, Equatable, Sendable {
    public let average: Int
    public let highest: Int
    /// Seconds in each of the five zones. Absent in build 64 and earlier.
    public let zones: [Int]?

    public init(average: Int, highest: Int, zones: [Int]? = nil) {
        self.average = average; self.highest = highest; self.zones = zones
    }
}

/// One finished (or ended) run, as kept in history.
public struct RunRecord: Sendable, Equatable, Codable, Identifiable {
    public let id: String
    public let activityID: String
    public let startedAt: Date
    public let seconds: Int
    /// True when a fixed activity ran its full length.
    public let completed: Bool
    /// Distance and climb, for activities recorded outdoors. Absent in older history.
    public let outdoor: OutdoorSummary?
    /// Heart rate, when the Watch measured it. Absent in older history.
    public let heart: HeartSummary?
    /// The sets done in a strength session. Absent in build 68 and earlier.
    public let strength: [LoggedExercise]?

    public init(id: String, activityID: String, startedAt: Date, seconds: Int, completed: Bool,
                outdoor: OutdoorSummary? = nil, heart: HeartSummary? = nil, strength: [LoggedExercise]? = nil) {
        self.id = id; self.activityID = activityID; self.startedAt = startedAt
        self.seconds = seconds; self.completed = completed; self.outdoor = outdoor
        self.heart = heart
        self.strength = strength
    }

    /// Long enough to keep, or it holds sets that were logged.
    public var isWorthKeeping: Bool {
        seconds >= Self.minimumSeconds || (seconds > 0 && strength?.isEmpty == false)
    }

    /// Runs shorter than this are taps by accident and are not kept.
    public static let minimumSeconds = 60

    /// The record for a session ended at `now`, or nil when it was too short. Logged
    /// sets are always kept.
    public static func make(from session: RunSession, now: Date, id: String,
                            outdoor: OutdoorSummary? = nil, heart: HeartSummary? = nil,
                            strength: [LoggedExercise]? = nil) -> RunRecord? {
        let sets = strength?.isEmpty == false ? strength : nil
        let seconds = max(session.elapsed(at: now), sets == nil ? 0 : 1)
        guard seconds >= minimumSeconds || sets != nil else { return nil }
        return RunRecord(id: id, activityID: session.activityID, startedAt: session.startedAt,
                         seconds: seconds, completed: session.isComplete(at: now), outdoor: outdoor,
                         heart: heart, strength: sets)
    }
}

public struct HistorySummary: Sendable, Equatable {
    public let records: [RunRecord]
    public let calendar: Calendar

    public init(records: [RunRecord], calendar: Calendar = .current) {
        self.records = records
        self.calendar = calendar
    }

    private func day(_ r: RunRecord) -> ISODay? { ISODay(date: r.startedAt, calendar: calendar) }

    /// Newest first.
    public var recent: [RunRecord] { records.sorted { $0.startedAt > $1.startedAt } }

    /// The last set logged for an exercise, in any earlier session.
    public func lastSet(exerciseID: String) -> LoggedSet? {
        records.filter { r in r.strength?.contains { $0.exerciseID == exerciseID && !$0.sets.isEmpty } == true }
            .max { $0.startedAt < $1.startedAt }?
            .strength?.first { $0.exerciseID == exerciseID }?.sets.last
    }

    public func totalSeconds(activityID: String) -> Int {
        records.filter { $0.activityID == activityID }.reduce(0) { $0 + $1.seconds }
    }

    /// Whole minutes over the seven days ending `today`.
    public func weekMinutes(today: ISODay) -> Int {
        let start = today.adding(days: -6)
        let secs = records.reduce(0) { sum, r in
            guard let d = day(r), d >= start, d <= today else { return sum }
            return sum + r.seconds
        }
        return secs / 60
    }

    /// Minutes of exercise over the seven days ending `today`. Chores, focus and rest do
    /// not count toward the WHO range.
    public func weekExerciseMinutes(today: ISODay, groupOf: (String) -> ActivityGroup?) -> Int {
        HistorySummary(records: records.filter { groupOf($0.activityID) == .exercise }, calendar: calendar)
            .weekMinutes(today: today)
    }

    /// Consecutive days with a run, ending today. A day that has not had its
    /// run yet does not break a streak: counting then starts from yesterday.
    public func streak(today: ISODay) -> Int {
        let days = Set(records.compactMap(day))
        var cursor = days.contains(today) ? today : today.adding(days: -1)
        var n = 0
        while days.contains(cursor) {
            n += 1
            cursor = cursor.adding(days: -1)
        }
        return n
    }
}
