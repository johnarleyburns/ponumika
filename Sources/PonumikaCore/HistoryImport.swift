import Foundation

/// One session in the exported file: the record, and its route when there is one.
public struct HistoryExportEntry: Encodable, Sendable {
    public let record: RunRecord
    public let route: [RoutePoint]?

    public init(record: RunRecord, route: [RoutePoint]?) { self.record = record; self.route = route }

    enum Keys: String, CodingKey { case route }

    /// The route sits beside the record's own fields, so older builds still read the file.
    public func encode(to encoder: Encoder) throws {
        try record.encode(to: encoder)
        if let route, route.count > 1 {
            var box = encoder.container(keyedBy: Keys.self)
            try box.encode(route, forKey: .route)
        }
    }
}

/// Reads a history file exported by Ponumika. Import only ever adds: nothing already
/// in history is changed, replaced or removed.
public struct HistoryImport: Equatable, Sendable {
    /// Sessions in the file that history does not have yet, oldest first.
    public let new: [RunRecord]
    /// Routes for the new sessions, by session id.
    public let routes: [String: [RoutePoint]]
    /// Sessions history already has, and repeats inside the file.
    public let duplicates: Int
    /// Entries that are not a believable session.
    public let rejected: Int

    public enum Failure: Error, Equatable { case notAHistoryFile }

    init(new: [RunRecord], routes: [String: [RoutePoint]], duplicates: Int, rejected: Int) {
        self.new = new; self.routes = routes; self.duplicates = duplicates; self.rejected = rejected
    }

    public init(data: Data, existing: [RunRecord], now: Date) throws {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        // One damaged entry must not hide the rest.
        guard let entries = try? decoder.decode([Entry].self, from: data) else { throw Failure.notAHistoryFile }
        guard entries.isEmpty || entries.contains(where: { $0.record != nil }) else { throw Failure.notAHistoryFile }
        var ids = Set(existing.map(\.id))
        var moments = Set(existing.map(Moment.init))
        var new: [RunRecord] = [], duplicates = 0, rejected = 0
        var routes: [String: [RoutePoint]] = [:]
        for entry in entries {
            guard let r = entry.record, !r.id.isEmpty, !r.activityID.isEmpty,
                  r.isWorthKeeping, r.seconds <= 48 * 3600,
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
            // Only ids this app could have made become file names.
            if let route = entry.route, route.count > 1, r.id.allSatisfy({ $0.isLetter || $0.isNumber || $0 == "-" }),
               route.allSatisfy({ abs($0.lat) <= 90 && abs($0.lon) <= 180 }) {
                routes[r.id] = route
            }
        }
        self.new = new.sorted { $0.startedAt < $1.startedAt }
        self.routes = routes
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
        let route: [RoutePoint]?
        init(from decoder: Decoder) throws {
            record = try? RunRecord(from: decoder)
            route = try? decoder.container(keyedBy: HistoryExportEntry.Keys.self).decode([RoutePoint].self, forKey: .route)
        }
    }
}
