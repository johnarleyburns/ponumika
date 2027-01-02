import Foundation

/// One suggestion for the Today hero: what to do, for how long, and why.
public struct Suggestion: Sendable, Equatable {
    public let activityID: String
    public let minutes: Int
    /// Plain reasons, best first. Empty means "Matches your day."
    public let reasons: [String]

    /// The hero title, for example "15-minute wind-down".
    public var title: String {
        let noun = Suggestion.nouns[activityID] ?? (ActivityCatalog.entry(id: activityID)?.name.lowercased() ?? activityID)
        return "\(minutes)-minute \(noun)"
    }

    public var why: String { reasons.isEmpty ? "Matches your day." : reasons.joined(separator: ". ") + "." }

    static let nouns: [String: String] = [
        "str": "strength session", "run": "easy run", "walk": "walk", "cyc": "ride", "row": "row",
        "swim": "swim", "ell": "elliptical", "stairs": "stair climb", "box": "boxing session",
        "dance": "dance session", "yoga": "yoga flow", "med": "meditation", "clean": "clean-up",
        "laundry": "laundry", "yard": "yard work", "cook": "cooking", "study": "study block",
        "read": "reading", "tasks": "task block", "sleep": "wind-down",
    ]
}

/// A local, explainable suggestion engine ported from the web prototype's `rcScore`
/// (prototype/src/v11.js): time-of-day priors, your habits, today's repeats and recovery.
/// Your goal and today's check-in lean it; weather arrives with its own feature; nothing here leaves the device.
public enum SuggestionEngine {
    /// Time-of-day priors: (start hour, end hour, weight).
    static let priors: [String: [(Double, Double, Double)]] = [
        "str": [(6, 9, 0.5), (16, 20, 0.8)], "run": [(6, 9, 0.8), (16, 19, 0.6)],
        "walk": [(7, 10, 0.5), (11, 14, 0.5), (16, 19, 0.6)], "cyc": [(7, 10, 0.4), (15, 18, 0.5)],
        "row": [(6, 9, 0.3), (17, 20, 0.3)], "swim": [(6, 9, 0.3), (17, 20, 0.3)],
        "ell": [(6, 9, 0.3), (17, 20, 0.3)], "stairs": [(12, 14, 0.3)], "box": [(17, 20, 0.5)],
        "dance": [(18, 21, 0.5)], "yoga": [(6, 9, 0.7), (19, 22, 0.8)],
        "med": [(5, 9, 0.7), (12, 14, 0.2), (20, 23, 0.7)], "clean": [(9, 13, 0.4)],
        "laundry": [(9, 13, 0.3)], "yard": [(9, 12, 0.4), (15, 18, 0.3)],
        "cook": [(7, 9, 0.3), (11, 13, 0.4), (16, 19, 0.7)], "study": [(8, 12, 0.6), (13, 17, 0.5)],
        "read": [(19, 23, 0.7), (12, 14, 0.2)], "tasks": [(8, 12, 0.6), (13, 17, 0.5)],
        "sleep": [(21, 24, 0.9), (0, 5, 0.9)],
    ]
    static let hard: Set<String> = ["run", "box", "row", "swim", "cyc", "stairs"]
    static let weekday: Set<String> = ["study", "tasks"]
    static let weekend: Set<String> = ["clean", "laundry", "yard", "cyc"]
    static let defaultMinutes: [String: Int] = [
        "str": 40, "run": 20, "walk": 20, "cyc": 30, "row": 20, "swim": 25, "ell": 25, "stairs": 15, "box": 20,
        "yoga": 15, "med": 10, "clean": 30, "laundry": 30, "yard": 30, "cook": 30, "study": 45, "read": 30,
        "tasks": 45, "sleep": 15, "dance": 20,
    ]

    /// Ranked suggestions, best first. "Something else" steps through the first six.
    public static func ranked(now: Date, history: [RunRecord], goal: CoachGoal = .general,
                              readiness: Readiness? = nil, calendar: Calendar = .current) -> [Suggestion] {
        let comps = calendar.dateComponents([.hour, .minute, .weekday], from: now)
        let hour = Double(comps.hour ?? 12) + Double(comps.minute ?? 0) / 60
        let weekend = comps.weekday == 1 || comps.weekday == 7
        let recent = history.filter { now.timeIntervalSince($0.startedAt) < 60 * 86_400 }
        let scored: [(id: String, score: Double, reasons: [(Double, String)])] = ActivityCatalog.all.compactMap { entry in
            let id = entry.id
            if id == "drive" { return nil }
            if id == "sleep" && hour < 21 && hour > 5 { return nil }
            var score = 0.0
            var reasons: [(Double, String)] = []
            func add(_ v: Double, _ text: String? = nil) {
                score += v
                if v > 0, let text { reasons.append((v, text)) }
            }
            let prior = (priors[id] ?? []).reduce(0) { $0 + (hour >= $1.0 && hour < $1.1 ? $1.2 : 0) }
            let part = hour < 11 ? "morning" : hour < 17 ? "afternoon" : hour < 21 ? "evening" : "night"
            let line: String
            switch id {
            case "str": line = "Evenings are a good time to lift"
            case "yoga": line = hour < 12 ? "A gentle way to start the day" : "A calm way to end the day"
            case "med": line = hour < 12 ? "A quiet start to the day" : "A quiet way to wind down"
            case "sleep": line = "Time to wind down"
            case "read": line = "A good evening wind-down"
            case "cook": line = "Around mealtime"
            case "study", "tasks": line = "A good focus window"
            default: line = "A good \(part) activity"
            }
            add(prior, line)
            if weekend && Self.weekend.contains(id) { add(0.4, "Weekend is a good time for it") }
            if !weekend && Self.weekday.contains(id) { add(0.3, "On a weekday focus block") }
            let habit = recent.filter {
                $0.activityID == id
                    && abs(Double(calendar.component(.hour, from: $0.startedAt)) - hour) <= 2
            }.count
            add(min(1.2, Double(habit) * 0.35), "You often do this around now")
            let last = recent.filter { $0.activityID == id }.map(\.startedAt).max()
            let hours = last.map { now.timeIntervalSince($0) / 3600 } ?? 999
            if id == "str" {
                if hours < 36 { add(-1.6) } else if hours >= 40 && hours < 120 {
                    add(0.5, "About \(Int((hours / 24).rounded())) days since your last strength session")
                } else if hours >= 120 { add(0.3, "It has been a while since strength") }
            } else if Self.hard.contains(id) && hours < 20 { add(-0.7) }
            if recent.contains(where: { $0.activityID == id && calendar.isDate($0.startedAt, inSameDayAs: now) }) {
                add(-1.2)
            }
            let yesterday = calendar.date(byAdding: .day, value: -1, to: now) ?? now
            let yest = recent.filter { calendar.isDate($0.startedAt, inSameDayAs: yesterday) }
            if yest.contains(where: { $0.activityID == id }) && id != "med" && id != "read" { add(-0.2) }
            let hardYesterday = yest.contains { $0.activityID == "str" || Self.hard.contains($0.activityID) }
            if hardYesterday && ["walk", "yoga", "med"].contains(id) {
                add(0.6, yest.contains { $0.activityID == "str" } ? "Light after yesterday's strength session"
                                                                 : "Light after yesterday's hard workout")
            }
            if goal.favors.contains(id) { add(0.35, "Fits your goal: \(goal.title)") }
            if let readiness, readiness.isLow, readiness.day == ISODay(date: now, calendar: calendar) {
                if id == "str" || Self.hard.contains(id) { add(-1.2) }
                if ["walk", "yoga", "med", "read"].contains(id) { add(0.7, "Gentle, because you said today is a low day") }
            }
            return score > -5 ? (id, score, reasons) : nil
        }
        return scored
            .sorted { $0.score != $1.score ? $0.score > $1.score : $0.id < $1.id }
            .map { item in
                let minutes = typicalMinutes(item.id, history: recent)
                let top = item.reasons.sorted { $0.0 > $1.0 }.prefix(2).map(\.1)
                return Suggestion(activityID: item.id, minutes: minutes, reasons: Array(top))
            }
    }

    /// The median of your last five lengths for the activity, else the usual length.
    static func typicalMinutes(_ id: String, history: [RunRecord]) -> Int {
        let mine = history.filter { $0.activityID == id }.sorted { $0.startedAt < $1.startedAt }.suffix(5)
            .map { $0.seconds / 60 }.sorted()
        if !mine.isEmpty { return max(5, min(90, mine[mine.count / 2])) }
        return defaultMinutes[id] ?? 20
    }
}

public extension SuggestionEngine {
    /// The line under the greeting (prototype `rcCtxLine`, without weather).
    static func contextLine(now: Date, history: [RunRecord], calendar: Calendar = .current) -> String {
        let yesterday = calendar.date(byAdding: .day, value: -1, to: now) ?? now
        let yest = history.filter { calendar.isDate($0.startedAt, inSameDayAs: yesterday) }
        if yest.contains(where: { $0.activityID == "str" }) { return "You lifted yesterday, so today can be lighter." }
        if !yest.isEmpty { return "You were active yesterday." }
        if history.isEmpty { return "Here is a good place to start." }
        return "Nothing logged yesterday, so a fresh start."
    }
}
