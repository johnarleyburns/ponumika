import Foundation

/// Reads and writes the schedule as one JSON file. Writes are atomic, and a file
/// that cannot be read is moved aside, never overwritten or deleted
/// (hard rule 1: never destroy user data).
public struct CalendarStorage: Sendable {
    public let url: URL

    public init(url: URL) { self.url = url }

    public enum LoadResult: Sendable, Equatable {
        case events([CalendarEvent])
        /// The file was unreadable; it was kept at `backup`.
        case recovered(backup: URL)
    }

    public func load() -> LoadResult {
        let fm = FileManager.default
        guard fm.fileExists(atPath: url.path) else { return .events([]) }
        do {
            let data = try Data(contentsOf: url)
            return .events(try JSONDecoder().decode([CalendarEvent].self, from: data))
        } catch {
            var n = 1
            var backup = url.appendingPathExtension("unreadable-\(n)")
            while fm.fileExists(atPath: backup.path) { n += 1; backup = url.appendingPathExtension("unreadable-\(n)") }
            try? fm.moveItem(at: url, to: backup)
            return .recovered(backup: backup)
        }
    }

    public func save(_ events: [CalendarEvent]) throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys, .prettyPrinted]
        try encoder.encode(events).write(to: url, options: .atomic)
    }
}
