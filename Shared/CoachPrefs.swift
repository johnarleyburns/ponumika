import Foundation
import PonumikaCore

/// Your goal, experience and today's check-in, as set on the iPhone. The Watch gets a copy.
enum CoachPrefs {
    static let goalKey = "coach.goal", experienceKey = "coach.experience", readyKey = "coach.ready"

    static var goal: CoachGoal { UserDefaults.standard.string(forKey: goalKey).flatMap(CoachGoal.init) ?? .general }
    static var experience: CoachExperience {
        UserDefaults.standard.string(forKey: experienceKey).flatMap(CoachExperience.init) ?? .intermediate
    }

    /// Today's check-in; yesterday's does not count.
    static func readiness(now: Date = Date()) -> Readiness? {
        readiness(from: UserDefaults.standard.string(forKey: readyKey) ?? "", now: now)
    }

    /// Stored as "2027-01-01 4".
    static func readiness(from text: String, now: Date = Date()) -> Readiness? {
        let parts = text.split(separator: " ")
        guard parts.count == 2, let day = ISODay(String(parts[0])), let n = Int(parts[1]),
              day == ISODay(date: now, calendar: .current) else { return nil }
        return Readiness(day: day, feeling: n)
    }

    static func text(feeling: Int, now: Date = Date()) -> String {
        ISODay(date: now, calendar: .current).map { "\($0) \(feeling)" } ?? ""
    }

    static func suggestions(history: [RunRecord], now: Date) -> [Suggestion] {
        SuggestionEngine.ranked(now: now, history: history, goal: goal, readiness: readiness(now: now))
    }
}
