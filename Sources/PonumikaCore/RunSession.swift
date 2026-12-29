import Foundation

/// One run of an activity. Pure value type: it stores wall-clock timestamps, so
/// the elapsed time is right after the app was suspended, the screen locked or
/// the phone relaunched. Callers pass `now`; nothing here owns a timer.
public struct RunSession: Sendable, Equatable {
    public enum State: Sendable, Equatable { case running, paused, finished }

    public let activityID: String
    public let duration: ActivityDuration
    public let startedAt: Date
    private var pausedTotal: TimeInterval = 0
    private var pausedAt: Date?
    private var endedAt: Date?

    public init(activityID: String, duration: ActivityDuration, startedAt: Date) {
        self.activityID = activityID
        self.duration = duration
        self.startedAt = startedAt
    }

    public var state: State {
        if endedAt != nil { return .finished }
        return pausedAt != nil ? .paused : .running
    }

    /// Seconds spent running, with the fraction: pauses are excluded, and the
    /// value stays frozen while paused or finished. A fixed activity never
    /// exceeds its length.
    public func elapsedExact(at now: Date) -> TimeInterval {
        let reference = endedAt ?? pausedAt ?? now
        var seconds = reference.timeIntervalSince(startedAt) - pausedTotal
        if case .fixed(let total) = duration { seconds = min(seconds, TimeInterval(total)) }
        return max(0, seconds)
    }

    /// Whole seconds spent running.
    public func elapsed(at now: Date) -> Int {
        Int(elapsedExact(at: now).rounded(.down))
    }

    /// The number the screen shows: remaining for fixed, elapsed for indefinite.
    public func displaySeconds(at now: Date) -> Int {
        RunClock(duration: duration).displaySeconds(elapsed: elapsed(at: now))
    }

    /// A fixed activity has run its full length.
    public func isComplete(at now: Date) -> Bool {
        RunClock(duration: duration).isFinished(elapsed: elapsed(at: now))
    }

    public mutating func pause(at now: Date) {
        guard state == .running else { return }
        pausedAt = now
    }

    public mutating func resume(at now: Date) {
        guard let began = pausedAt, endedAt == nil else { return }
        pausedTotal += max(0, now.timeIntervalSince(began))
        pausedAt = nil
    }

    /// Ends the run. Finishing while paused keeps the frozen time.
    public mutating func finish(at now: Date) {
        guard endedAt == nil else { return }
        endedAt = pausedAt ?? now
        pausedAt = nil
    }
}
