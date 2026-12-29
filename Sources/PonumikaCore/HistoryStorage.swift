import Foundation

/// Run history as one JSON file, with the same promise as the schedule: writes
/// are atomic and an unreadable file is moved aside, never deleted.
public struct HistoryStorage: Sendable {
    public let url: URL
    public init(url: URL) { self.url = url }

    public enum LoadResult: Sendable, Equatable {
        case records([RunRecord])
        case recovered(backup: URL)
    }

    public func load() -> LoadResult {
        let fm = FileManager.default
        guard fm.fileExists(atPath: url.path) else { return .records([]) }
        do {
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            return .records(try decoder.decode([RunRecord].self, from: Data(contentsOf: url)))
        } catch {
            var n = 1
            var backup = url.appendingPathExtension("unreadable-\(n)")
            while fm.fileExists(atPath: backup.path) { n += 1; backup = url.appendingPathExtension("unreadable-\(n)") }
            try? fm.moveItem(at: url, to: backup)
            return .recovered(backup: backup)
        }
    }

    public func save(_ records: [RunRecord]) throws {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.sortedKeys, .prettyPrinted]
        try encoder.encode(records).write(to: url, options: .atomic)
    }
}
