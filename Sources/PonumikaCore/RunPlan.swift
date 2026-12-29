import Foundation

/// What starting an activity from Today runs: its length and its tips.
public struct RunPlan: Sendable, Equatable, Identifiable {
    public var id: String { entry.id }
    public let entry: CatalogEntry
    public let duration: ActivityDuration
    public let schedule: TipSchedule

    /// Fixed length by default (30 minutes, meditation 10). Driving and strength
    /// have no set length: a workout ends when its sets are done.
    public init(entry: CatalogEntry, minutes: Int? = nil, openEnded: Bool = false) {
        self.entry = entry
        if openEnded || entry.mode == .voice || entry.id == "str" {
            duration = .indefinite
        } else {
            duration = .fixed(seconds: 60 * (minutes ?? ActivityCatalog.defaultMinutes(for: entry.id)))
        }
        schedule = TipSchedule(duration: duration, tips: TipLibrary.tips(for: entry.id))
    }

    public func newSession(at now: Date) -> RunSession {
        RunSession(activityID: entry.id, duration: duration, startedAt: now)
    }
}

extension RunPlan: Hashable {
    /// A plan is identified by its activity, so navigation can hold one.
    public func hash(into hasher: inout Hasher) { hasher.combine(entry.id) }
}

/// How the clock reads on screen: m:ss, or h:mm:ss from one hour.
public enum ClockText {
    public static func text(seconds: Int) -> String {
        let s = max(0, seconds)
        let h = s / 3600, m = (s % 3600) / 60, sec = s % 60
        return h > 0
            ? "\(h):" + twoDigits(m) + ":" + twoDigits(sec)
            : "\(m):" + twoDigits(sec)
    }

    private static func twoDigits(_ n: Int) -> String { n < 10 ? "0\(n)" : "\(n)" }
}
