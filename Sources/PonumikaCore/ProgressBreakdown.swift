import Foundation

public enum ProgressRange: String, Sendable, CaseIterable, Equatable {
    case today, week, allTime

    public var title: String {
        switch self {
        case .today: "Today"
        case .week: "Week"
        case .allTime: "All time"
        }
    }
}

/// Where the time went in a range: by category, by activity, and the waking time
/// that was not logged ("Uncategorized", as in the prototype).
public struct ProgressBreakdown: Sendable, Equatable {
    public struct ActivityRow: Sendable, Equatable, Identifiable {
        public let activityID: String
        public let sessions: Int
        public let seconds: Int
        public var id: String { activityID }
    }

    public let range: ProgressRange
    public let activities: [ActivityRow]
    public let groupSeconds: [ActivityGroup: Int]
    public let loggedSeconds: Int
    /// Days the range spans; all time spans from the first record to today.
    public let days: Int

    /// `groupOf` maps an activity id to its category (nil: counted as logged, not categorized).
    public init(records: [RunRecord], range: ProgressRange, today: ISODay, calendar: Calendar = .current,
                groupOf: (String) -> ActivityGroup?) {
        let start: ISODay?
        switch range {
        case .today: start = today
        case .week: start = today.adding(days: -6)
        case .allTime: start = nil
        }
        let inRange = records.filter { r in
            guard let d = ISODay(date: r.startedAt, calendar: calendar) else { return false }
            if d > today { return false }
            if let start { return d >= start }
            return true
        }
        var per: [String: (Int, Int)] = [:]
        var groups: [ActivityGroup: Int] = [:]
        for r in inRange {
            let cur = per[r.activityID] ?? (0, 0)
            per[r.activityID] = (cur.0 + 1, cur.1 + r.seconds)
            if let g = groupOf(r.activityID) { groups[g, default: 0] += r.seconds }
        }
        self.range = range
        activities = per.map { ActivityRow(activityID: $0.key, sessions: $0.value.0, seconds: $0.value.1) }
            .sorted { $0.seconds != $1.seconds ? $0.seconds > $1.seconds : $0.activityID < $1.activityID }
        groupSeconds = groups
        loggedSeconds = inRange.reduce(0) { $0 + $1.seconds }
        switch range {
        case .today: days = 1
        case .week: days = 7
        case .allTime:
            let firsts = inRange.compactMap { ISODay(date: $0.startedAt, calendar: calendar) }
            if let first = firsts.min() {
                var n = 1
                var cursor = first
                while cursor < today, n < 3650 { cursor = cursor.adding(days: 1); n += 1 }
                days = n
            } else { days = 1 }
        }
    }

    /// Waking time not logged: waking hours for each day in range, minus what was logged. Never negative.
    public func uncategorizedSeconds(wakingHoursPerDay: Int) -> Int {
        max(0, days * wakingHoursPerDay * 3600 - loggedSeconds)
    }
}
