import Foundation

/// The five kinds of round, in workout order (prototype `BXS`). The focus lines
/// are standard gym practice, not from a trial; the UI does not present them as
/// sourced.
public enum BoxingSection: Int, Sendable, CaseIterable, Codable {
    case rope, shadow, heavy, speed, abs

    public var title: String {
        switch self {
        case .rope: return "Jump rope"
        case .shadow: return "Shadow boxing"
        case .heavy: return "Heavy bag"
        case .speed: return "Speed bag"
        case .abs: return "Ab work"
        }
    }

    /// One line per round, cycling when a section has more rounds than lines.
    public var focus: [String] {
        switch self {
        case .rope: return ["Easy bounce: light hops on the balls of your feet, wrists turning the rope.",
                            "Speed up: quick small hops, relaxed shoulders.",
                            "Switch steps: alternate feet like jogging in place.",
                            "Boxer skip: stay light and keep the rope close to the floor."]
        case .shadow: return ["Jab only. Snap it out and back to your chin.",
                              "Jab, cross. Turn your hips with the cross.",
                              "Jab, cross, hook. Keep your back hand guarding your chin.",
                              "Add head movement: slip left and right between combinations.",
                              "Free round: move, mix punches and stay balanced."]
        case .heavy: return ["Jab and cross with full hip rotation.",
                             "Jab, cross, lead hook.",
                             "Body shots: bend your knees and hook to the body.",
                             "Move around the bag, then punch. Never plant flat-footed.",
                             "Power round: fewer, harder punches, back to guard every time.",
                             "Speed round: quick light combinations.",
                             "Jab, cross, hook, cross.",
                             "Finish strong: steady pace, hands up."]
        case .speed: return ["Find the rhythm: front, back, back. Keep your elbows up.",
                             "Smooth circles with loose shoulders."]
        case .abs: return ["Crunches or sit-ups at a steady pace. Breathe out as you rise.",
                           "Plank hold, then leg raises with your lower back pressed down."]
        }
    }
}

public enum BoxingRoutineKind: String, Sendable, CaseIterable, Codable {
    case amateur, pro, custom

    public var title: String {
        switch self {
        case .amateur: return "Amateur"
        case .pro: return "Pro"
        case .custom: return "Custom"
        }
    }

    /// Rounds per section: 2 rope, 2 shadow, 4 heavy, 1 speed, 1 abs; Pro doubles each.
    public var rounds: [Int]? {
        switch self {
        case .amateur: return [2, 2, 4, 1, 1]
        case .pro: return [4, 4, 8, 2, 2]
        case .custom: return nil
        }
    }
}

/// Round time (2 or 3 min) and rest (30 or 60 s) are always the person's to set.
public struct BoxingSettings: Sendable, Equatable, Codable {
    public var kind: BoxingRoutineKind = .amateur
    public var customRounds: [Int] = [2, 2, 4, 1, 1]
    public var roundSeconds = 120
    public var restSeconds = 30
    public var warmUpSeconds = 300
    public var coolDownSeconds = 300

    public init() {}

    public static let roundRange = 15...600
    public static let restRange = 5...180
    public static let warmRange = 0...1200

    /// Rounds per section for the chosen routine, never negative.
    public var rounds: [Int] {
        (kind.rounds ?? customRounds).map { max(0, $0) }
    }

    /// Settings with every value brought inside its range.
    public func clamped() -> BoxingSettings {
        var c = self
        c.roundSeconds = min(max(roundSeconds, Self.roundRange.lowerBound), Self.roundRange.upperBound)
        c.restSeconds = min(max(restSeconds, Self.restRange.lowerBound), Self.restRange.upperBound)
        c.warmUpSeconds = min(max(warmUpSeconds, Self.warmRange.lowerBound), Self.warmRange.upperBound)
        c.coolDownSeconds = min(max(coolDownSeconds, Self.warmRange.lowerBound), Self.warmRange.upperBound)
        if c.customRounds.count != BoxingSection.allCases.count { c.customRounds = [2, 2, 4, 1, 1] }
        return c
    }
}

public struct BoxingStep: Sendable, Equatable {
    public enum Kind: Sendable, Equatable { case warmUp, work, rest, coolDown }
    public let kind: Kind
    public let startSecond: Int
    public let seconds: Int
    public let section: BoxingSection?
    /// Round within its section (1-based), and how many the section has.
    public let round: Int
    public let roundsInSection: Int
    /// Round counted over the whole workout (1-based), and the total.
    public let overall: Int
    public let totalRounds: Int
    public let focus: String
    /// For a rest: what comes next.
    public let next: String?

    public var endSecond: Int { startSecond + seconds }
}

public enum BoxingPlan {
    static let warmUpText = "Easy jog in place, arm circles, light shadow boxing. Build up slowly and loosen your shoulders and hips."
    static let coolDownText = "Walk it out. Slow breathing, then gentle stretches for shoulders, hips and calves."

    public static func totalRounds(_ s: BoxingSettings) -> Int { s.rounds.reduce(0, +) }

    public static func totalSeconds(_ s: BoxingSettings) -> Int {
        let c = s.clamped()
        let n = totalRounds(c)
        return c.warmUpSeconds + c.coolDownSeconds + n * c.roundSeconds + max(0, n - 1) * c.restSeconds
    }

    /// The workout as consecutive steps: warm-up, rounds with rests between them,
    /// cool-down. Empty sections are skipped.
    public static func steps(_ settings: BoxingSettings) -> [BoxingStep] {
        let s = settings.clamped()
        let rounds = s.rounds
        let n = totalRounds(s)
        var out: [BoxingStep] = []
        var t = 0
        func add(_ kind: BoxingStep.Kind, _ secs: Int, _ section: BoxingSection?, round: Int, of count: Int,
                 overall: Int, focus: String, next: String? = nil) {
            out.append(BoxingStep(kind: kind, startSecond: t, seconds: secs, section: section, round: round,
                                  roundsInSection: count, overall: overall, totalRounds: n, focus: focus, next: next))
            t += secs
        }
        if s.warmUpSeconds > 0 { add(.warmUp, s.warmUpSeconds, nil, round: 0, of: 0, overall: 0, focus: warmUpText) }
        var g = 0
        for section in BoxingSection.allCases {
            let count = rounds[section.rawValue]
            guard count > 0 else { continue }
            for k in 0..<count {
                g += 1
                add(.work, s.roundSeconds, section, round: k + 1, of: count, overall: g,
                    focus: section.focus[k % section.focus.count])
                if g < n {
                    let next: String
                    if k + 1 < count {
                        next = "\(section.title), round \(k + 2) of \(count)"
                    } else {
                        let following = BoxingSection.allCases.dropFirst(section.rawValue + 1).first { rounds[$0.rawValue] > 0 }!
                        next = "\(following.title), round 1 of \(rounds[following.rawValue])"
                    }
                    add(.rest, s.restSeconds, section, round: k + 1, of: count, overall: g,
                        focus: "Breathe, shake out your hands and sip some water.", next: next)
                }
            }
        }
        if s.coolDownSeconds > 0 { add(.coolDown, s.coolDownSeconds, nil, round: 0, of: 0, overall: n, focus: coolDownText) }
        return out
    }

    /// The step running at `elapsed` seconds; the last step once time is up.
    public static func step(at elapsed: Int, in steps: [BoxingStep]) -> BoxingStep? {
        guard let last = steps.last else { return nil }
        return steps.last { $0.startSecond <= max(0, elapsed) } ?? steps.first ?? last
    }
}
