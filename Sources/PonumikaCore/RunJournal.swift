import Foundation

/// A safety copy of the session in progress, already in the shape history keeps. Written
/// after every set, so a crash or a flat battery loses nothing that was logged.
public struct RunJournal: Sendable {
    public let url: URL
    public init(url: URL) { self.url = url }

    public func save(_ record: RunRecord) throws {
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(record).write(to: url, options: .atomic)
    }

    public func record() -> RunRecord? {
        (try? Data(contentsOf: url)).flatMap { try? JSONDecoder().decode(RunRecord.self, from: $0) }
    }

    /// Only after the record is in history, or the person chose to discard it.
    public func clear() { try? FileManager.default.removeItem(at: url) }

    /// Puts what was left behind into history with `add`, which returns whether it is
    /// saved. Until it is, the copy stays.
    public func recover(add: (RunRecord) -> Bool) {
        guard let record = record() else { return }
        if add(record) { clear() }
    }
}
