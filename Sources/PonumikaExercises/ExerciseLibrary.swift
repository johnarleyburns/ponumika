import Foundation
import FreeExerciseDBPlusPlus

/// What a list row or detail page needs to know about one exercise.
public struct ExerciseSummary: Sendable, Equatable, Identifiable {
    public let id: String
    public let name: String
    public let primaryMuscles: [String]
    public let secondaryMuscles: [String]
    /// "barbell", "body only" and so on, as the database spells it.
    public let equipment: String?
    public let level: String?
    /// "compound" or "isolation" when the database says.
    public let mechanic: String?
    /// The database category, e.g. "strength" or "stretching".
    public let category: String?
    public let instructions: [String]
    /// Movement patterns, e.g. "squat" or "horizontal_pull".
    public let patterns: [String]
}

/// The exercise database (free-exercise-db-plusplus), seen through the few
/// questions Ponumika asks of it. Read-only; nothing is stored.
public struct ExerciseLibrary: Sendable {
    private let database: FEDatabase
    private let locale: Locale

    public init(database: FEDatabase, locale: Locale = Locale(identifier: "en")) {
        self.database = database
        self.locale = locale
    }

    /// The database that ships inside the package.
    public static func bundled(locale: Locale = Locale(identifier: "en")) throws -> ExerciseLibrary {
        ExerciseLibrary(database: try FEDatabase.bundled(), locale: locale)
    }

    public var count: Int { database.count }

    private func summary(_ e: Exercise) -> ExerciseSummary {
        func text(_ key: String) -> String? {
            if case .string(let s)? = e.source?[key] { return s }
            return nil
        }
        return ExerciseSummary(
            id: e.exerciseId,
            name: e.preferredName(locale: locale),
            primaryMuscles: e.annotation.direct,
            secondaryMuscles: e.annotation.indirect,
            equipment: text("equipment"),
            level: text("level"),
            mechanic: text("mechanic"),
            category: text("category"),
            instructions: e.instructions(for: locale),
            patterns: e.annotation.patterns)
    }

    public func exercise(id: String) -> ExerciseSummary? {
        (try? database.getExercise(id)).map(summary)
    }

    /// Exercises whose name, alias or id contains `query`, ordered by name.
    /// An empty query lists everything. `muscle` keeps only exercises that work
    /// that muscle directly.
    /// Every kind of equipment an exercise needs, A to Z ("body only" included).
    public var equipmentTypes: [String] {
        Array(Set(database.allExercises.values.compactMap { summary($0).equipment })).sorted()
    }

    public func search(_ query: String = "", muscle: String? = nil, equipment: Set<String>? = nil,
                       limit: Int = 200) -> [ExerciseSummary] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        let base = trimmed.isEmpty ? Array(database.allExercises.values) : database.findExercises(containing: trimmed, locale: locale)
        let filtered = muscle.map { m in base.filter { $0.annotation.direct.contains(m) } } ?? base
        // With a list of equipment, keep exercises that need none of it or only what is listed.
        return filtered.map(summary)
            .filter { e in
                guard let equipment, !equipment.isEmpty else { return true }
                guard let need = e.equipment else { return true }
                return need == "body only" || equipment.contains(need)
            }
            .sorted { ($0.name.lowercased(), $0.id) < ($1.name.lowercased(), $1.id) }
            .prefix(max(0, limit))
            .map { $0 }
    }

    /// Three moves to start with, so Strength never opens on an empty list: one for the
    /// legs, one press, one pull. Only beginner compound lifts for the equipment listed
    /// (dumbbells when nothing is listed) or none. `day` rotates them; the same day always
    /// gives the same three. A starting point to edit, not a programme.
    public func starter(equipment: Set<String> = [], day: Int) -> [ExerciseSummary] {
        let gear = equipment.isEmpty ? ["dumbbell"] : equipment
        let pool = search("", equipment: gear, limit: .max).filter {
            $0.category == "strength" && $0.mechanic == "compound" && $0.level == "beginner" && $0.equipment != nil
        }
        let slots: [Set<String>] = [["squat", "lunge", "step_up", "conventional_deadlift", "hip_hinge"],
                                    ["horizontal_press", "incline_press", "vertical_press"],
                                    ["horizontal_pull", "vertical_pull"]]
        return slots.compactMap { slot in
            let fits = pool.filter { !slot.isDisjoint(with: $0.patterns) }
            return fits.isEmpty ? nil : fits[abs(day) % fits.count]
        }
    }

    /// Muscles any exercise works directly, with how many exercises each has.
    public var muscles: [(name: String, count: Int)] {
        var counts: [String: Int] = [:]
        for e in database.allExercises.values {
            for m in e.annotation.direct { counts[m, default: 0] += 1 }
        }
        return counts.map { (name: $0.key, count: $0.value) }.sorted { $0.name < $1.name }
    }
}
