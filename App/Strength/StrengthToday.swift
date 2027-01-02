import Foundation
import PonumikaCore
import PonumikaExercises

/// The strength exercises for a day, the same on iPhone and Watch.
enum StrengthToday {
    /// Read once: decoding the database takes a moment.
    static let library = try? ExerciseLibrary.bundled()

    static func item(_ e: ExerciseSummary, goal: StrengthGoal) -> PlannedExercise {
        CoachPrefs.experience.adjust(.make(exerciseID: e.id, name: e.name, compound: e.mechanic == "compound",
                                           stretching: e.category == "stretching", goal: goal))
    }

    static var equipment: Set<String> {
        Set((UserDefaults.standard.string(forKey: "equip.selected") ?? "").split(separator: ",").map(String.init))
    }

    static func items(library: ExerciseLibrary, equipment: Set<String>, day: Int) -> [PlannedExercise] {
        library.starter(equipment: equipment, day: day).map { item($0, goal: CoachPrefs.goal.strengthGoal) }
    }

    /// Two weeks of exercises for the Watch, with the last set of each to start from.
    @MainActor
    static func sendToWatch(history: HistoryStore) async {
        let gear = equipment
        let records = history.records
        let today = StrengthPlans.day(of: Date())
        // Reading the exercise database takes a moment: not on the main thread.
        let plans = await Task.detached(priority: .utility) { () -> StrengthPlans? in
            guard let library else { return nil }
            let past = HistorySummary(records: records)
            return StrengthPlans(days: (today..<today + StrengthPlans.daysSent).map { day in
                let plan = StrengthToday.items(library: library, equipment: gear, day: day)
                let last = plan.compactMap { i in past.lastSet(exerciseID: i.exerciseID).map { (i.exerciseID, $0) } }
                return StrengthPlans.Day(day: day, items: plan, last: Dictionary(last) { a, _ in a })
            })
        }.value
        if let plans { PlanSync.shared.push(strength: plans) }
    }
}
