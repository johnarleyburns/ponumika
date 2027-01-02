import Foundation

/// What you train for. It sets strength sets and reps, and leans what Today suggests.
public enum CoachGoal: String, Codable, CaseIterable, Sendable {
    case general, strength, muscle, endurance, calm

    public var title: String {
        switch self {
        case .general: "General fitness"
        case .strength: "Strength"
        case .muscle: "Muscle size"
        case .endurance: "Endurance"
        case .calm: "Calm and recovery"
        }
    }

    public var strengthGoal: StrengthGoal {
        switch self {
        case .strength: .strength
        case .endurance: .endurance
        case .general, .muscle, .calm: .muscle
        }
    }

    var favors: Set<String> {
        switch self {
        case .general: []
        case .strength, .muscle: ["str"]
        case .endurance: ["run", "cyc", "row", "swim", "walk"]
        case .calm: ["yoga", "med", "walk", "sleep"]
        }
    }
}

public enum CoachExperience: String, Codable, CaseIterable, Sendable {
    case beginner, intermediate, advanced

    public var title: String {
        switch self {
        case .beginner: "New"
        case .intermediate: "Some"
        case .advanced: "Experienced"
        }
    }

    /// One set fewer when new, one more when experienced; never under two. Holds stay as they are.
    public func adjust(_ item: PlannedExercise) -> PlannedExercise {
        guard !item.isTimed else { return item }
        var new = item
        switch self {
        case .beginner: new.sets = max(2, item.sets - 1)
        case .intermediate: break
        case .advanced: new.sets = item.sets + 1
        }
        return new
    }
}

/// How you feel, 1 to 5, for one day only.
public struct Readiness: Codable, Equatable, Sendable {
    public let day: ISODay
    public let feeling: Int

    public init(day: ISODay, feeling: Int) { self.day = day; self.feeling = max(1, min(5, feeling)) }

    public var title: String { feeling >= 4 ? "Ready" : feeling == 3 ? "Steady" : "Take it easy" }
    public var isLow: Bool { feeling <= 2 }
}

// MARK: Tests

/// A check you can repeat. Its result is only ever compared with your own.
public enum FitnessTest: String, CaseIterable, Sendable, Identifiable {
    case oneRepMax = "e1rm", pushUps = "push", pullUps = "pull", plank, hollow, cooper, wingate
    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .oneRepMax: "Strength, estimated 1-rep max"
        case .pushUps: "Push-ups"
        case .pullUps: "Pull-ups"
        case .plank: "Plank hold"
        case .hollow: "Hollow hold"
        case .cooper: "Cooper 12-minute run"
        case .wingate: "Wingate bike test"
        }
    }

    public var how: String {
        switch self {
        case .oneRepMax: "Estimated from a hard set of 2 to 10 reps. Use the same lift each time."
        case .pushUps: "As many as you can with good form, no time limit."
        case .pullUps: "As many strict ones as you can, no swinging."
        case .plank: "On your forearms, until your form breaks."
        case .hollow: "On your back, arms and legs off the floor, until your lower back lifts."
        case .cooper: "As far as you can in 12 minutes, on a track or a flat road."
        case .wingate: "30 seconds all-out on a bike that shows watts. Enter your average power."
        }
    }

    /// Results of `oneRepMax` are kept in pounds and shown in your unit.
    public var unit: String {
        switch self {
        case .oneRepMax: "lb"
        case .pushUps, .pullUps: "reps"
        case .plank, .hollow: "seconds"
        case .cooper: "metres"
        case .wingate: "watts"
        }
    }

    /// Weeks until it is worth doing again.
    public var retestWeeks: Int {
        switch self {
        case .oneRepMax: 8
        case .cooper, .wingate: 12
        default: 6
        }
    }

    public var isAllOut: Bool { self == .cooper || self == .wingate }

    public var source: TipSource? {
        func doi(_ title: String, _ id: String) -> TipSource { TipSource(title: title, url: URL(string: "https://doi.org/\(id)")) }
        switch self {
        case .oneRepMax: return doi("Brzycki 1993, JOPERD: predicting a one-rep max from reps to fatigue", "10.1080/07303084.1993.10606684")
        case .pushUps: return doi("Yang et al. 2019, JAMA Network Open: push-up capacity in active men", "10.1001/jamanetworkopen.2018.8341")
        case .plank: return doi("Strand et al. 2014, Journal of Human Kinetics: norms for the forearm plank", "10.2478/hukin-2014-0011")
        case .cooper: return doi("Cooper 1968, JAMA: a means of assessing maximal oxygen intake", "10.1001/jama.1968.03140030033008")
        case .wingate: return doi("Bar-Or 1987, Sports Medicine: the Wingate anaerobic test", "10.2165/00007256-198704060-00001")
        case .pullUps, .hollow: return nil
        }
    }

    /// Brzycki's formula. Nil outside 1 to 10 reps, where it is not meant to be used.
    public static func oneRepMax(weight: Double, reps: Int) -> Double? {
        guard weight > 0, (1...10).contains(reps) else { return nil }
        return weight * 36 / Double(37 - reps)
    }
}

public struct TestResult: Codable, Equatable, Sendable, Identifiable {
    public let id: String
    public let at: Date
    public let value: Double
    public init(id: String = UUID().uuidString, at: Date, value: Double) { self.id = id; self.at = at; self.value = value }
}

public struct TestLog: Codable, Equatable, Sendable {
    /// By test id, oldest first. Ids this version does not know are kept.
    public private(set) var results: [String: [TestResult]] = [:]
    public init() {}

    public func results(_ t: FitnessTest) -> [TestResult] { results[t.id] ?? [] }

    public mutating func add(_ r: TestResult, to t: FitnessTest) {
        guard r.value > 0, r.value.isFinite else { return }
        results[t.id, default: []].append(r)
        results[t.id]?.sort { $0.at < $1.at }
    }

    public mutating func remove(id: String, from t: FitnessTest) { results[t.id]?.removeAll { $0.id == id } }

    /// Days until the next one makes sense; 0 when it is time, nil with no result.
    public func daysToRetest(_ t: FitnessTest, now: Date) -> Int? {
        guard let last = results(t).last else { return nil }
        let due = last.at.addingTimeInterval(Double(t.retestWeeks) * 7 * 86_400)
        return max(0, Int((due.timeIntervalSince(now) / 86_400).rounded(.up)))
    }
}

// MARK: Race plan

private extension ISODay {
    /// Days since a fixed day, so two days can be subtracted.
    var number: Int {
        let y = month > 2 ? year : year - 1
        let m = month > 2 ? month - 3 : month + 9
        return 365 * y + y / 4 - y / 100 + y / 400 + (153 * m + 2) / 5 + day
    }
}

public enum RaceGoal: String, Codable, CaseIterable, Sendable {
    case fiveK = "5k", tenK = "10k", half, marathon = "mar", sprint, olympic = "oly"

    public var title: String {
        switch self {
        case .fiveK: "5 km"
        case .tenK: "10 km"
        case .half: "Half marathon"
        case .marathon: "Marathon"
        case .sprint: "Sprint triathlon"
        case .olympic: "Olympic triathlon"
        }
    }

    public var isTriathlon: Bool { self == .sprint || self == .olympic }

    /// The longest run the plan builds to, in metres.
    public var longestRun: Double {
        switch self {
        case .fiveK, .sprint: 8_000
        case .tenK, .olympic: 14_000
        case .half: 18_000
        case .marathon: 31_000
        }
    }

    var taperWeeks: Int {
        switch self {
        case .fiveK, .tenK, .sprint: 1
        case .half, .marathon, .olympic: 2
        }
    }
}

/// The longest run of each week until a race. No run is more than a tenth longer than the
/// longest before it.
public struct RacePlan: Equatable, Sendable {
    public enum Phase: String, Sendable { case build = "Build", lighter = "Lighter", taper = "Taper" }
    public struct Week: Equatable, Sendable, Identifiable {
        public let id: Int
        public let phase: Phase
        public let meters: Double
    }

    public static let shortest = 3_000.0
    public let weeks: [Week]
    public let goal: RaceGoal

    public init(goal: RaceGoal, weeks count: Int, longest: Double) {
        self.goal = goal
        let n = max(1, min(30, count))
        let taper = min(goal.taperWeeks, max(1, n - 2))
        var current = max(Self.shortest, longest)
        func tidy(_ m: Double) -> Double { (m / 100).rounded(.down) * 100 }
        weeks = (1...n).map { i in
            if i > n - taper { return Week(id: i, phase: .taper, meters: max(Self.shortest, tidy(current * (i == n ? 0.5 : 0.7)))) }
            if i % 4 == 0 { return Week(id: i, phase: .lighter, meters: tidy(current * 0.8)) }
            current = tidy(min(max(goal.longestRun, current), current * 1.1))
            return Week(id: i, phase: .build, meters: current)
        }
    }

    public var longest: Double { weeks.map(\.meters).max() ?? 0 }
    /// There is not enough time to build to the usual longest run.
    public var fallsShort: Bool { longest < goal.longestRun * 0.9 }

    /// Whole weeks to a race day, this week included; nil once it has passed.
    public static func weeks(from today: ISODay, to race: ISODay) -> Int? {
        let days = race.number - today.number
        return days < 0 ? nil : days / 7 + 1
    }

    /// The longest run recorded outdoors in the last 30 days, in metres.
    public static func longestRun(in records: [RunRecord], now: Date) -> Double? {
        records.filter { $0.activityID == "run" && $0.startedAt <= now && now.timeIntervalSince($0.startedAt) <= 30 * 86_400 }
            .compactMap { $0.outdoor?.distanceMeters }.max()
    }

    public static let science: [(claim: String, detail: String, source: TipSource)] = [
        ("No run more than 10% past your longest in 30 days", "5,205 runners followed for 18 months: longer jumps in one run went with more overuse injuries. It shows a link, not a cause.",
         TipSource(title: "Frandsen et al. 2025, British Journal of Sports Medicine", url: URL(string: "https://doi.org/10.1136/bjsports-2024-109380"))),
        ("Taper: about half the distance, the same intensity", "27 studies: two weeks with 41 to 60% less volume worked best.",
         TipSource(title: "Bosquet et al. 2007, Medicine & Science in Sports & Exercise", url: URL(string: "https://doi.org/10.1249/mss.0b013e31806010e0"))),
        ("Taper for endurance, up to 21 days", "14 studies of endurance athletes agree.",
         TipSource(title: "Wang et al. 2023, PLOS ONE", url: URL(string: "https://doi.org/10.1371/journal.pone.0282838"))),
        ("Marathon: weekly distance and long runs go with finish time", "85 studies of marathon runners. A link, not a cause.",
         TipSource(title: "Doherty et al. 2020, Journal of Science and Medicine in Sport", url: URL(string: "https://doi.org/10.1016/j.jsams.2019.09.013"))),
        ("Marathon: a longest run of about 31 km", "In 92 published plans the longest run averaged 31 to 35 km. It describes common practice, not which plan works best.",
         TipSource(title: "Knopp et al. 2024, Sports Medicine - Open", url: URL(string: "https://doi.org/10.1186/s40798-024-00717-5")))
    ]
}
