import Foundation

/// What a strength session is for. Defaults from the prototype (`GOALS`).
public enum StrengthGoal: String, Sendable, CaseIterable, Codable {
    case strength, muscle, endurance

    public var title: String {
        switch self {
        case .strength: return "Strength"
        case .muscle: return "Muscle"
        case .endurance: return "Endurance"
        }
    }

    var sets: Int { switch self { case .strength: return 4; case .muscle: return 3; case .endurance: return 2 } }
    var compoundReps: ClosedRange<Int> {
        switch self { case .strength: return 3...6; case .muscle: return 8...12; case .endurance: return 12...20 }
    }
    var isolationReps: ClosedRange<Int> {
        switch self { case .strength: return 6...10; case .muscle: return 10...15; case .endurance: return 15...20 }
    }
    var restSeconds: Int { switch self { case .strength: return 150; case .muscle: return 90; case .endurance: return 60 } }
}

public struct LoggedSet: Sendable, Equatable, Codable {
    public let reps: Int
    /// In pounds; screens show it in the chosen unit.
    public let weight: Double
    /// How hard it felt, 1 to 10 (RPE). Nil when it was not entered.
    public let effort: Double?

    public init(reps: Int, weight: Double, effort: Double? = nil) {
        self.reps = reps; self.weight = weight; self.effort = effort
    }
}

/// One exercise as it was done, kept in history.
public struct LoggedExercise: Sendable, Equatable, Codable, Identifiable {
    public let exerciseID: String
    public let name: String
    public let sets: [LoggedSet]
    /// `reps` are seconds held.
    public let isTimed: Bool

    public var id: String { exerciseID }

    public init(exerciseID: String, name: String, sets: [LoggedSet], isTimed: Bool = false) {
        self.exerciseID = exerciseID; self.name = name; self.sets = sets; self.isTimed = isTimed
    }
}

/// One exercise in the plan: how many sets, the rep range, the rest after a set.
public struct PlannedExercise: Sendable, Equatable, Codable, Identifiable {
    public var exerciseID: String
    /// The name to show where the exercise database is not available (the Watch).
    public var name: String
    public var sets: Int
    public var reps: ClosedRange<Int>
    public var restSeconds: Int
    /// Stretches are held for `reps` seconds instead of repeated.
    public var isTimed: Bool
    public var done: [LoggedSet]
    public var note: String

    public var id: String { exerciseID }

    public init(exerciseID: String, name: String = "", sets: Int, reps: ClosedRange<Int>, restSeconds: Int,
                isTimed: Bool = false, done: [LoggedSet] = [], note: String = "") {
        self.exerciseID = exerciseID; self.name = name; self.sets = sets; self.reps = reps
        self.restSeconds = restSeconds; self.isTimed = isTimed; self.done = done; self.note = note
    }

    public var isFinished: Bool { done.count >= sets }

    /// Sets for the open-ended "free sets" item, which has no planned length.
    public static let freeSets = PlannedExercise(exerciseID: "free", name: "Free sets", sets: 99, reps: 8...12, restSeconds: 90)

    /// A new item from the goal's defaults. Compound lifts get the full sets and
    /// rest; isolation work one set fewer (at least two) and 30 s less (at least 45).
    public static func make(exerciseID: String, name: String = "", compound: Bool, stretching: Bool,
                            goal: StrengthGoal) -> PlannedExercise {
        if stretching {
            return PlannedExercise(exerciseID: exerciseID, name: name, sets: 1, reps: 30...30, restSeconds: 10, isTimed: true)
        }
        return PlannedExercise(
            exerciseID: exerciseID,
            name: name,
            sets: compound ? goal.sets : max(2, goal.sets - 1),
            reps: compound ? goal.compoundReps : goal.isolationReps,
            restSeconds: compound ? goal.restSeconds : max(45, goal.restSeconds - 30))
    }
}

/// A strength session in progress or being planned. Pure value type: time comes
/// in as `now`, nothing here owns a timer.
public struct StrengthWorkout: Sendable, Equatable, Codable {
    public private(set) var items: [PlannedExercise]
    public private(set) var currentIndex: Int
    public private(set) var restEndsAt: Date?
    public private(set) var isRunning: Bool

    public init(items: [PlannedExercise] = []) {
        self.items = items
        self.currentIndex = 0
        self.restEndsAt = nil
        self.isRunning = false
    }

    public var current: PlannedExercise? { items.indices.contains(currentIndex) ? items[currentIndex] : nil }
    /// Everything done so far, for history. The same exercise twice is one entry.
    public var logged: [LoggedExercise] {
        var out: [LoggedExercise] = []
        for item in items where !item.done.isEmpty {
            if let i = out.firstIndex(where: { $0.exerciseID == item.exerciseID }) {
                out[i] = LoggedExercise(exerciseID: item.exerciseID, name: out[i].name, sets: out[i].sets + item.done,
                                        isTimed: item.isTimed)
            } else {
                out.append(LoggedExercise(exerciseID: item.exerciseID, name: item.name, sets: item.done, isTimed: item.isTimed))
            }
        }
        return out
    }
    public var isComplete: Bool { !items.isEmpty && items.allSatisfy(\.isFinished) }

    public mutating func start() { isRunning = true; restEndsAt = nil }

    /// Whole seconds of rest left, or nil when not resting.
    public func restRemaining(at now: Date) -> Int? {
        guard let end = restEndsAt, end > now else { return nil }
        return Int(end.timeIntervalSince(now).rounded(.up))
    }

    /// The next exercise with sets left, looking forward from `index` and
    /// wrapping round; nil when everything is done.
    public func nextUnfinished(after index: Int) -> Int? {
        guard !items.isEmpty else { return nil }
        for k in 1...items.count {
            let j = (index + k) % items.count
            if !items[j].isFinished { return j }
        }
        return nil
    }

    /// Records a set on the current exercise. Starts the rest after it, and moves
    /// to the next exercise once this one has all its sets. Returns false when
    /// there is nothing to log.
    @discardableResult
    public mutating func logSet(reps: Int, weight: Double, effort: Double? = nil, at now: Date) -> Bool {
        guard items.indices.contains(currentIndex), !items[currentIndex].isFinished else { return false }
        items[currentIndex].done.append(LoggedSet(reps: max(0, reps), weight: max(0, weight),
                                                   effort: effort.map { min(10, max(1, $0)) }))
        let rest = items[currentIndex].restSeconds
        if items[currentIndex].isFinished {
            guard let next = nextUnfinished(after: currentIndex) else { restEndsAt = nil; return true }
            currentIndex = next
        }
        restEndsAt = now.addingTimeInterval(TimeInterval(rest))
        return true
    }

    /// After a pause: the rest goes on from where it was when the pause began.
    public mutating func resumeRest(pausedAt: Date, now: Date) {
        guard let end = restEndsAt, end > pausedAt, now > pausedAt else { return }
        restEndsAt = end.addingTimeInterval(now.timeIntervalSince(pausedAt))
    }

    public mutating func skipRest() { restEndsAt = nil }

    public mutating func go(to index: Int) {
        guard items.indices.contains(index) else { return }
        currentIndex = index
        restEndsAt = nil
    }

    // MARK: Planning (works before and during a session)

    /// Appends, or while running inserts right after the current exercise.
    public mutating func add(_ item: PlannedExercise) {
        if isRunning { items.insert(item, at: min(currentIndex + 1, items.count)) } else { items.append(item) }
    }

    /// Takes an exercise out. Sets already done are never thrown away: that exercise
    /// stays in the list as finished, with the sets it has.
    public mutating func remove(at index: Int) {
        guard items.indices.contains(index) else { return }
        if isRunning, !items[index].done.isEmpty {
            items[index].sets = items[index].done.count
            if index == currentIndex, let next = nextUnfinished(after: index) { currentIndex = next }
            return
        }
        items.remove(at: index)
        if index < currentIndex { currentIndex -= 1 }
        if currentIndex >= items.count { currentIndex = max(0, items.count - 1) }
    }

    public mutating func move(_ index: Int, by delta: Int) {
        let j = index + delta
        guard items.indices.contains(index), items.indices.contains(j) else { return }
        items.swapAt(index, j)
        if currentIndex == index { currentIndex = j } else if currentIndex == j { currentIndex = index }
    }

    /// Swaps exercise `index` for another. Mid-way through an exercise while
    /// running, the sets already done stay with the old one and the new one takes
    /// the sets left. Otherwise it replaces the old one with the same sets and rest.
    public mutating func swap(at index: Int, with replacement: PlannedExercise) {
        guard items.indices.contains(index) else { return }
        var new = replacement
        let old = items[index]
        let doneCount = old.done.count
        if isRunning, doneCount > 0, doneCount < old.sets {
            new.sets = old.sets - doneCount
            new.reps = old.reps
            items[index].sets = doneCount
            items.insert(new, at: index + 1)
            if currentIndex == index { currentIndex = index + 1 }
        } else {
            new.sets = old.sets
            new.reps = old.reps
            new.restSeconds = old.restSeconds
            items[index] = new
        }
    }
}
