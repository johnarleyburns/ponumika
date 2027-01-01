import Foundation

/// Reads a history file exported by Ponumika. Import only ever adds: nothing already
/// in history is changed, replaced or removed.
public struct HistoryImport: Equatable, Sendable {
    /// Sessions in the file that history does not have yet, oldest first.
    public let new: [RunRecord]
    /// Sessions history already has, and repeats inside the file.
    public let duplicates: Int
    /// Entries that are not a believable session.
    public let rejected: Int

    public enum Failure: Error, Equatable { case notAHistoryFile }

    public init(data: Data, existing: [RunRecord], now: Date) throws {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        // One damaged entry must not hide the rest.
        guard let entries = try? decoder.decode([Entry].self, from: data) else { throw Failure.notAHistoryFile }
        guard entries.isEmpty || entries.contains(where: { $0.record != nil }) else { throw Failure.notAHistoryFile }
        var ids = Set(existing.map(\.id))
        var moments = Set(existing.map(Moment.init))
        var new: [RunRecord] = [], duplicates = 0, rejected = 0
        for entry in entries {
            guard let r = entry.record, !r.id.isEmpty, !r.activityID.isEmpty,
                  r.seconds >= RunRecord.minimumSeconds, r.seconds <= 48 * 3600,
                  r.startedAt <= now.addingTimeInterval(24 * 3600) else {
                rejected += 1
                continue
            }
            guard !ids.contains(r.id), !moments.contains(Moment(r)) else {
                duplicates += 1
                continue
            }
            ids.insert(r.id)
            moments.insert(Moment(r))
            new.append(r)
        }
        self.new = new.sorted { $0.startedAt < $1.startedAt }
        self.duplicates = duplicates
        self.rejected = rejected
    }

    /// The same activity starting in the same second is the same session.
    private struct Moment: Hashable {
        let activityID: String
        let second: Int
        init(_ r: RunRecord) {
            activityID = r.activityID
            second = Int(r.startedAt.timeIntervalSince1970.rounded(.down))
        }
    }

    private struct Entry: Decodable {
        let record: RunRecord?
        init(from decoder: Decoder) throws { record = try? RunRecord(from: decoder) }
    }
}
