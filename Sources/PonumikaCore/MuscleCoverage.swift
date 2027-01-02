import Foundation

/// How many sets each muscle group had. A set counts whole for the muscles an exercise
/// trains directly and half for those that help, as in free-exercise-db-plusplus.
/// Stretches do not count.
public struct MuscleCoverage: Equatable, Sendable {
    public struct Group: Equatable, Sendable, Identifiable {
        public let name: String
        public let sets: Double
        public var id: String { name }
    }

    public let groups: [Group]
    public let map: MuscleMap
    public var isEmpty: Bool { map.primary.isEmpty && map.secondary.isEmpty }

    private static let members: [(String, [String])] = [
        ("Chest", ["chest"]), ("Back", ["lats", "middle_back"]), ("Shoulders", ["shoulders"]), ("Biceps", ["biceps"]),
        ("Triceps", ["triceps"]), ("Quads", ["quadriceps"]), ("Hamstrings", ["hamstrings"]), ("Glutes", ["glutes"]),
        ("Calves", ["calves"]), ("Abs", ["abdominals"])
    ]

    /// `muscles` gives an exercise's direct and helping muscles, or nil to leave it out.
    public init(_ done: [LoggedExercise], muscles: (String) -> MuscleMap?) {
        var sets: [String: Double] = [:]
        var direct: [String] = [], helping: [String] = []
        for e in done where !e.sets.isEmpty {
            guard let m = muscles(e.exerciseID) else { continue }
            for k in m.primary { sets[k, default: 0] += Double(e.sets.count); if !direct.contains(k) { direct.append(k) } }
            for k in m.secondary { sets[k, default: 0] += Double(e.sets.count) / 2; if !helping.contains(k) { helping.append(k) } }
        }
        groups = Self.members.map { name, keys in Group(name: name, sets: keys.map { sets[$0] ?? 0 }.max() ?? 0) }
        map = MuscleMap(primary: direct, secondary: helping)
    }

    /// The seven days ending `today`.
    public static func week(_ records: [RunRecord], today: ISODay, calendar: Calendar = .current, muscles: (String) -> MuscleMap?) -> MuscleCoverage {
        let first = today.adding(days: -6)
        return MuscleCoverage(records.filter { r in
            ISODay(date: r.startedAt, calendar: calendar).map { $0 >= first && $0 <= today } ?? false
        }.flatMap { $0.strength ?? [] }, muscles: muscles)
    }
}
