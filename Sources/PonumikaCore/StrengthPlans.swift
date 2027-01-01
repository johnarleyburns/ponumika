import Foundation

/// The strength exercises for the coming days, made on the iPhone (which has the
/// exercise database) and kept on the Watch. Two weeks are sent, so the Watch stays
/// right when the iPhone is not opened for a while.
public struct StrengthPlans: Codable, Equatable, Sendable {
    public struct Day: Codable, Equatable, Sendable {
        public let day: Int
        public let items: [PlannedExercise]
        /// The last set of each of these exercises, by exercise id, to start from.
        public let last: [String: LoggedSet]

        public init(day: Int, items: [PlannedExercise], last: [String: LoggedSet] = [:]) {
            self.day = day; self.items = items; self.last = last
        }
    }

    public static let daysSent = 14
    public let days: [Day]

    public init(days: [Day]) { self.days = days.filter { !$0.items.isEmpty }.sorted { $0.day < $1.day } }

    /// Whole days since 1 January 1970 on the wall calendar, so the exercises change at
    /// midnight where you are.
    public static func day(of date: Date, calendar: Calendar = .current) -> Int {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        var utc = Calendar(identifier: .gregorian)
        utc.timeZone = TimeZone(secondsFromGMT: 0) ?? utc.timeZone
        let noon = utc.date(from: DateComponents(year: c.year, month: c.month, day: c.day, hour: 12)) ?? date
        return Int((noon.timeIntervalSince1970 / 86_400).rounded(.down))
    }

    /// The plan for a day. After the last day sent it goes round again; nil when nothing
    /// has been sent.
    public func plan(for day: Int) -> Day? {
        guard !days.isEmpty else { return nil }
        if let exact = days.first(where: { $0.day == day }) { return exact }
        let first = days[0].day
        let n = days.count
        return days[((day - first) % n + n) % n]
    }
}
