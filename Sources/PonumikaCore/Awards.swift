import Foundation

/// Something to reach, worked out from your history each time. Nothing is stored, so
/// nothing can be lost or out of step.
public struct Award: Equatable, Sendable, Identifiable {
    public let id: String
    public let title: String
    public let have: Double
    public let goal: Double
    public var isEarned: Bool { have >= goal }
    /// 0 to 1.
    public var progress: Double { min(1, max(0, have / goal)) }
}

public enum Awards {
    static let steps = [1, 5, 10, 25, 50]

    /// The ten for one activity: sessions, then hours.
    public static func ladder(activityID: String, name: String, records: [RunRecord]) -> [Award] {
        let mine = records.filter { $0.activityID == activityID }
        let hours = Double(mine.reduce(0) { $0 + $1.seconds }) / 3600
        return steps.map { Award(id: "\(activityID):s\($0)", title: $0 == 1 ? "First \(name) session" : "\($0) \(name) sessions", have: Double(mine.count), goal: Double($0)) }
            + steps.map { Award(id: "\(activityID):h\($0)", title: "\($0) \($0 == 1 ? "hour" : "hours") of \(name)", have: hours, goal: Double($0)) }
    }

    /// The ones across everything: days in a row, variety, total time.
    public static func overall(records: [RunRecord], calendar: Calendar = .current) -> [Award] {
        let days = Set(records.compactMap { ISODay(date: $0.startedAt, calendar: calendar) }).sorted()
        var best = 0, run = 0
        var last: ISODay?
        for d in days {
            run = last?.adding(days: 1) == d ? run + 1 : 1
            best = max(best, run)
            last = d
        }
        let kinds = Set(records.map(\.activityID)).count
        let hours = Double(records.reduce(0) { $0 + $1.seconds }) / 3600
        return [3, 7, 14].map { Award(id: "g:streak\($0)", title: "\($0) days in a row", have: Double(best), goal: Double($0)) }
            + [3, 5, 8].map { Award(id: "g:var\($0)", title: "\($0) different activities", have: Double(kinds), goal: Double($0)) }
            + [10, 25, 100].map { Award(id: "g:tot\($0)", title: "\($0) hours in total", have: hours, goal: Double($0)) }
    }

    /// The nearest one not earned yet.
    public static func next(_ list: [Award]) -> Award? {
        list.filter { !$0.isEarned }.max { $0.progress < $1.progress }
    }

    /// What the newest record earned: for the page after an activity.
    public static func justEarned(records: [RunRecord], name: (String) -> String?, calendar: Calendar = .current) -> [Award] {
        guard let newest = records.max(by: { $0.startedAt < $1.startedAt }) else { return [] }
        func earned(_ r: [RunRecord]) -> [Award] {
            (ladder(activityID: newest.activityID, name: name(newest.activityID) ?? "activity", records: r) + overall(records: r, calendar: calendar))
                .filter(\.isEarned)
        }
        let before = Set(earned(records.filter { $0.id != newest.id }).map(\.id))
        return earned(records).filter { !before.contains($0.id) }
    }
}

/// How long you listened, by day and kind. Counted on this device only.
public struct ListeningLog: Codable, Equatable, Sendable {
    public enum Kind: String, CaseIterable, Sendable {
        case music, apple, book, podcast, read, radio
        public var title: String {
            switch self {
            case .music: "Music"
            case .apple: "Apple Music"
            case .book: "Audiobooks"
            case .podcast: "Podcasts"
            case .read: "Read with AI"
            case .radio: "Radio"
            }
        }
    }

    /// Day, then kind, then seconds.
    public private(set) var days: [String: [String: Int]] = [:]
    public init() {}

    public mutating func add(_ seconds: Int, of kind: Kind, on day: ISODay) {
        days[day.description, default: [:]][kind.rawValue, default: 0] += seconds
    }

    public func seconds(on day: ISODay) -> Int { days[day.description]?.values.reduce(0, +) ?? 0 }

    /// The seven days ending `today`, by kind, most first.
    public func week(ending today: ISODay) -> [(kind: Kind, seconds: Int)] {
        let recent = (0..<7).compactMap { days[today.adding(days: -$0).description] }
        return Kind.allCases.map { k in (k, recent.reduce(0) { $0 + ($1[k.rawValue] ?? 0) }) }
            .filter { $0.1 > 0 }.sorted { $0.1 > $1.1 }
    }
}
