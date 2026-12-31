import Foundation

/// How many tips you want: the prototype's Coaching style.
public enum CoachingStyle: String, Sendable, CaseIterable, Equatable {
    case full, light, safety

    public var title: String {
        switch self {
        case .full: "All tips"
        case .light: "Light"
        case .safety: "Safety only"
        }
    }

    /// Prototype `skp`: "Safety only" keeps just safety cues; "Light" drops every second
    /// cue (by its place in the full list) except safety cues.
    public func filter(_ tips: [TimedTip]) -> [TimedTip] {
        tips.enumerated().filter { i, t in
            if t.kind == "safety" { return true }
            switch self {
            case .full: return true
            case .light: return i % 2 == 0
            case .safety: return false
            }
        }.map(\.element)
    }
}

/// Meditation's own guidance: spoken prompts and bells, as in the prototype.
public struct MeditationSettings: Sendable, Equatable {
    public var guided: Bool
    /// Minutes between interval bells; 0 = none.
    public var intervalMinutes: Int

    public init(guided: Bool = true, intervalMinutes: Int = 0) {
        self.guided = guided
        self.intervalMinutes = intervalMinutes
    }

    public static let intervals = [0, 2, 5, 10]
}

/// What a run says and when it rings: tips after the coaching style, plus bells.
public struct RunGuidance: Sendable, Equatable {
    public let schedule: TipSchedule
    /// Seconds into the run at which a bell rings, besides the one at the start.
    public let bells: [Int]

    public init(plan: RunPlan, style: CoachingStyle, meditation: MeditationSettings) {
        guard plan.entry.id == "med" else {
            schedule = TipSchedule(duration: plan.duration, tips: style.filter(plan.schedule.tips))
            bells = []
            return
        }
        switch plan.duration {
        case .fixed(let total):
            var tips = meditation.guided ? TipLibrary.meditationPrompts : []
            if meditation.guided, total >= 180 {
                tips.append(TipLibrary.meditationClosing(fraction: Double(total - 18) / Double(total)))
            }
            schedule = TipSchedule(duration: plan.duration, tips: tips)
            var rings: [Int] = []
            if meditation.intervalMinutes > 0 {
                var t = meditation.intervalMinutes * 60
                while t < total - 30 { rings.append(t); t += meditation.intervalMinutes * 60 }
            }
            rings.append(max(0, total - 4))
            bells = rings
        case .indefinite:
            schedule = TipSchedule(duration: plan.duration, tips: [])
            var rings: [Int] = []
            if meditation.intervalMinutes > 0 {
                var t = meditation.intervalMinutes * 60
                while t < 7200 { rings.append(t); t += meditation.intervalMinutes * 60 }
            }
            bells = rings
        }
    }

    /// How many bells have rung by `elapsed` seconds.
    public func bellsRung(by elapsed: Int) -> Int { bells.filter { $0 <= elapsed }.count }
}
