import Foundation

/// When each tip is due during a run. Fixed activities fire tips at fractions of
/// their length; indefinite ones show one tip per 30 minutes, cycling.
public struct TipSchedule: Sendable, Equatable {
    public let duration: ActivityDuration
    public let tips: [TimedTip]

    public init(duration: ActivityDuration, tips: [TimedTip]) {
        self.duration = duration
        self.tips = tips
    }

    /// Seconds at which each fixed tip fires, in tip order.
    private func thresholds(total: Int) -> [Int] {
        tips.map { Int((Double(total) * $0.fraction).rounded(.down)) }
    }

    /// The tip to show now: the latest one whose time has come.
    public func current(elapsed: Int) -> TimedTip? {
        guard !tips.isEmpty else { return nil }
        switch duration {
        case .indefinite:
            guard let i = RunClock(duration: duration).tipIndex(elapsed: elapsed, count: tips.count) else { return nil }
            return tips[i]
        case .fixed(let total):
            let due = zip(tips, thresholds(total: total)).filter { $0.1 <= max(0, elapsed) }
            return due.last?.0
        }
    }

    /// Tips that became due after `previous` (nil: nothing has fired yet) up to
    /// and including `elapsed`. Call once per tick with the last value you passed
    /// so each tip fires exactly once, even if ticks were skipped.
    public func due(after previous: Int?, upTo elapsed: Int) -> [TimedTip] {
        guard !tips.isEmpty, elapsed >= 0 else { return [] }
        let lower = previous ?? -1
        guard elapsed > lower else { return [] }
        switch duration {
        case .fixed(let total):
            return zip(tips, thresholds(total: total))
                .filter { $0.1 > lower && $0.1 <= elapsed }
                .map { $0.0 }
        case .indefinite:
            let interval = RunClock.indefiniteTipInterval
            let first = (lower < 0) ? 0 : (lower / interval + 1)
            let last = elapsed / interval
            guard first <= last else { return [] }
            return (first...last).map { tips[$0 % tips.count] }
        }
    }
}

public extension ActivityCatalog {
    /// Default length in minutes when the person has not chosen one
    /// (prototype `sel.min`: 30, meditation 10).
    static func defaultMinutes(for id: String) -> Int {
        id == "med" ? 10 : 30
    }
}
