import Foundation

/// The four headings on Today, in display order (docs/DESIGN_SYSTEM.md, "Today").
public enum ActivityGroup: String, Sendable, CaseIterable, Equatable, Codable {
    case exercise, home, focus, onTheGoAndRest

    public var title: String {
        switch self {
        case .exercise: return "Exercise"
        case .home: return "Home"
        case .focus: return "Focus"
        case .onTheGoAndRest: return "On the go and rest"
        }
    }
}

/// How an activity presents while it runs.
public enum ActivityMode: String, Sendable, Equatable {
    case glance   // look at the screen now and then
    case dim      // quiet, low light (yoga, reading, meditation, sleep)
    case voice    // eyes elsewhere: driving
}

/// Which stick-figure pose stands in for the activity on tiles until the full
/// animated figure lands with the run screen (milestone 2).
public enum FigureStyle: String, Sendable, Equatable {
    case standing, curl, stride, cheer
}

public struct GradientHex: Sendable, Equatable {
    public let top: String
    public let bottom: String
}

public struct ActivitySection: Sendable, Equatable, Identifiable {
    public let group: ActivityGroup
    public let entries: [CatalogEntry]
    public var id: ActivityGroup { group }
}

public struct CatalogEntry: Sendable, Equatable, Identifiable {
    public let id: String
    public let name: String
    public let summary: String
    public let bpm: Int
    public let group: ActivityGroup
    public let mode: ActivityMode
    public let gradient: GradientHex
    public let figure: FigureStyle
    /// Which prototype scene draws this activity: its own id, or the one a custom activity "looks like".
    public let figureID: String
}

/// Every built-in activity, in the fixed order the owner chose. The order never
/// changes at runtime: Today shows exactly this sequence under four headings.
/// Mirrors `CATS` and `ART` in the web prototype (prototype/src/hig.js, v6data.js).
public enum ActivityCatalog {
    public static let all: [CatalogEntry] = [
        entry("str", "Strength", "Photos · planner · sets & rests", 128, .exercise, .glance, "#0f3b44", "#07151d", .curl),
        entry("run", "Running", "Cadence-matched music", 165, .exercise, .glance, "#ff8a5c", "#6a3fa0", .stride),
        entry("walk", "Walking", "Pace-matched music", 112, .exercise, .glance, "#7fd3a0", "#2b6d68", .stride),
        entry("cyc", "Cycling", "Spin-matched music", 100, .exercise, .glance, "#5cc8ff", "#1b4d7a", .stride),
        entry("row", "Rowing", "Erg or boat, steady or intervals", 130, .exercise, .glance, "#4fa3d1", "#17365d", .stride),
        entry("swim", "Swimming", "Laps, steady or intervals", 120, .exercise, .glance, "#2fb6e8", "#0b3f7a", .stride),
        entry("ell", "Elliptical", "Low-impact cardio", 125, .exercise, .glance, "#7a5cff", "#2a1a6a", .stride),
        entry("stairs", "Stair Climber", "Stairs or machine", 130, .exercise, .glance, "#ff7a59", "#5a1e55", .stride),
        entry("box", "Boxing", "Round-based bag and rope workouts", 150, .exercise, .glance, "#5a1520", "#1a0b10", .curl),
        entry("dance", "Dance", "Music you move to", 124, .exercise, .glance, "#ff6aa8", "#4b1d6e", .cheer),
        entry("yoga", "Yoga", "Calm pads · paced poses", 58, .exercise, .dim, "#f6a96b", "#7b4fa0", .cheer),
        entry("clean", "Cleaning", "Tidy, dust, mop and reset", 104, .home, .glance, "#6fb5e6", "#3a6fa8", .standing),
        entry("laundry", "Laundry", "Sort, wash, dry, fold", 96, .home, .glance, "#4aa8ff", "#143a7a", .standing),
        entry("yard", "Yard Work", "Lift smart, hydrate", 100, .home, .glance, "#8fd7ff", "#3a9a5a", .standing),
        entry("cook", "Cooking", "Kitchen time", 96, .home, .glance, "#4a2a14", "#150c08", .standing),
        entry("study", "Study", "Focus blocks with breaks", 70, .focus, .dim, "#3a2a1a", "#0e1a22", .standing),
        entry("read", "Reading", "Quiet reading blocks", 60, .focus, .dim, "#6a4a2a", "#1c1209", .standing),
        entry("tasks", "Tasks", "Office work, accounts, taxes", 70, .focus, .glance, "#2a3b57", "#0e1a2c", .standing),
        entry("med", "Meditation", "Timer, bell and guidance", 50, .focus, .dim, "#3b2d6e", "#0a0a1f", .standing),
        entry("drive", "Driving", "Voice only · eyes on the road", 0, .onTheGoAndRest, .voice, "#ff9a5c", "#3b2a5e", .standing),
        entry("sleep", "Sleep", "Rest & unwind", 50, .onTheGoAndRest, .dim, "#142a5c", "#050a1c", .standing)
    ]

    public static func entry(id: String) -> CatalogEntry? {
        all.first { $0.id == id }
    }

    public static func entries(in group: ActivityGroup) -> [CatalogEntry] {
        all.filter { $0.group == group }
    }

    /// Groups in display order, each with its entries in fixed order.
    public static var groups: [ActivitySection] {
        ActivityGroup.allCases.map { ActivitySection(group: $0, entries: entries(in: $0)) }
    }

    private static func entry(_ id: String, _ name: String, _ summary: String, _ bpm: Int,
                              _ group: ActivityGroup, _ mode: ActivityMode,
                              _ top: String, _ bottom: String, _ figure: FigureStyle) -> CatalogEntry {
        CatalogEntry(id: id, name: name, summary: summary, bpm: bpm, group: group, mode: mode,
                     gradient: GradientHex(top: top, bottom: bottom), figure: figure, figureID: id)
    }
}
