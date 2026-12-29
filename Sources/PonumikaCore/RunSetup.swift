import Foundation

/// How long to go for.
public enum LengthChoice: Sendable, Equatable, Hashable {
    case minutes(Int)
    case untilIEnd

    public var title: String {
        switch self {
        case .minutes(let m): return "\(m) min"
        case .untilIEnd: return "Until I end"
        }
    }
}

public enum RunSetup {
    /// Strength, boxing and yoga set their own length inside their own screens.
    public static func hasOwnSetup(_ activityID: String) -> Bool { ["str", "box", "yoga"].contains(activityID) }

    /// The lengths offered before a run (prototype `durHtml` and `medLenSheet`).
    /// Driving has no length to choose.
    public static func choices(for activityID: String) -> [LengthChoice] {
        if activityID == "drive" || hasOwnSetup(activityID) { return [] }
        let minutes = activityID == "med" ? [5, 10, 15, 20, 30, 45, 60] : [15, 30, 45, 60]
        return minutes.map { .minutes($0) } + [.untilIEnd]
    }

    public static func defaultChoice(for activityID: String) -> LengthChoice {
        .minutes(ActivityCatalog.defaultMinutes(for: activityID))
    }
}

public extension RunPlan {
    /// The plan for a chosen length. "Until I end" runs open-ended, and its tips
    /// repeat every 30 minutes.
    init(entry: CatalogEntry, choice: LengthChoice) {
        switch choice {
        case .minutes(let m): self.init(entry: entry, minutes: m)
        case .untilIEnd: self.init(entry: entry, openEnded: true)
        }
    }
}
