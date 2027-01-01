import Foundation

/// How long an activity runs. `.indefinite` activities count elapsed time up
/// instead of remaining time down (see docs/PLAN.md, "Open-ended activities").
public enum ActivityDuration: Sendable, Equatable, Codable {
    case fixed(seconds: Int)
    case indefinite

    public var isIndefinite: Bool {
        if case .indefinite = self { return true }
        return false
    }
}

/// A source backing a tip shown during an activity. Tips without a source
/// must be flagged "No source yet" in the UI, never presented as fact.
public struct TipSource: Sendable, Equatable, Codable {
    public let title: String
    public let url: URL?

    public init(title: String, url: URL?) {
        self.title = title
        self.url = url
    }
}

public struct Tip: Sendable, Equatable, Codable, Identifiable {
    public var id: String { text }
    public let text: String
    public let source: TipSource?

    public init(text: String, source: TipSource?) {
        self.text = text
        self.source = source
    }

    /// True when the UI must show a "No source yet" flag.
    public var needsSourceFlag: Bool { source == nil }
}

public struct Activity: Sendable, Equatable, Codable, Identifiable {
    public let id: String
    public var name: String
    public var duration: ActivityDuration
    public var tips: [Tip]

    public init(id: String, name: String, duration: ActivityDuration, tips: [Tip] = []) {
        self.id = id
        self.name = name
        self.duration = duration
        self.tips = tips
    }
}
