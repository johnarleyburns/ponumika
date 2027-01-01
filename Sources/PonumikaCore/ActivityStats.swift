import Foundation

/// "0", "32 min" or "1.6 h", as on the prototype's Progress page.
public enum DurationText {
    public static func short(seconds: Int) -> String {
        guard seconds > 0 else { return "0" }
        let minutes = max(1, Int((Double(seconds) / 60).rounded()))
        guard minutes >= 60 else { return "\(minutes) min" }
        let hours = (Double(minutes) / 6).rounded() / 10
        return hours == hours.rounded() ? "\(Int(hours)) h" : "\(hours) h"
    }
}

/// One activity's numbers for its Progress page.
public struct ActivityStats: Equatable, Sendable {
    public struct Day: Equatable, Sendable {
        public let date: Date
        public let seconds: Int
    }

    /// The last seven days, oldest first, ending today.
    public let days: [Day]
    public let weekSeconds: Int
    public let totalSeconds: Int
    /// Newest first.
    public let sessions: [RunRecord]

    public init(records: [RunRecord], activityID: String, now: Date, calendar: Calendar = .current) {
        let mine = records.filter { $0.activityID == activityID }
        let today = calendar.startOfDay(for: now)
        days = (0..<7).reversed().compactMap { back in
            guard let date = calendar.date(byAdding: .day, value: -back, to: today) else { return nil }
            let seconds = mine.filter { calendar.isDate($0.startedAt, inSameDayAs: date) }.reduce(0) { $0 + $1.seconds }
            return Day(date: date, seconds: seconds)
        }
        weekSeconds = days.reduce(0) { $0 + $1.seconds }
        totalSeconds = mine.reduce(0) { $0 + $1.seconds }
        sessions = mine.sorted { $0.startedAt > $1.startedAt }
    }
}
