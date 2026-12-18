import Foundation

/// Pure, deterministic clock math for a running activity. No timers here:
/// callers pass in elapsed seconds, so the logic is testable and identical on
/// phone and watch.
public struct RunClock: Sendable, Equatable {
    public let duration: ActivityDuration
    /// Tips repeat every 30 minutes for indefinite activities.
    public static let indefiniteTipInterval = 30 * 60

    public init(duration: ActivityDuration) {
        self.duration = duration
    }

    /// Seconds to display: remaining for fixed, elapsed for indefinite.
    public func displaySeconds(elapsed: Int) -> Int {
        switch duration {
        case .fixed(let total): return max(0, total - max(0, elapsed))
        case .indefinite: return max(0, elapsed)
        }
    }

    public func isFinished(elapsed: Int) -> Bool {
        switch duration {
        case .fixed(let total): return elapsed >= total
        case .indefinite: return false
        }
    }

    /// Index of the tip to show at `elapsed`, cycling through `count` tips.
    public func tipIndex(elapsed: Int, count: Int) -> Int? {
        guard count > 0 else { return nil }
        let interval = Self.indefiniteTipInterval
        return (max(0, elapsed) / interval) % count
    }
}
