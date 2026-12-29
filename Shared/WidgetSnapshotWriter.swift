import Foundation
import WidgetKit
import PonumikaCore

/// Keeps the widget snapshot in the shared App Group folder up to date. Each
/// call recomputes only its own half (runs or schedule) from what the store
/// already holds in memory, so user data files are never re-read here. The
/// snapshot is derived data; if the group folder is unavailable nothing happens.
enum WidgetSnapshotWriter {
    static func fileURL() -> URL? {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: WidgetSnapshot.appGroup)?
            .appendingPathComponent(WidgetSnapshot.fileName)
    }

    static func read() -> WidgetSnapshot? {
        guard let url = fileURL(), let data = try? Data(contentsOf: url) else { return nil }
        return WidgetSnapshot.decode(data)
    }

    static func refresh(records: [RunRecord]? = nil, events: [CalendarEvent]? = nil, now: Date = Date()) {
        guard let url = fileURL() else { return }
        var snapshot = read() ?? .empty(now: now)
        if let records { snapshot = snapshot.updating(records: records, now: now, calendar: .current) }
        if let events { snapshot = snapshot.updating(events: events, now: now, calendar: .current) }
        guard let data = try? snapshot.encoded() else { return }
        try? data.write(to: url, options: .atomic)
        WidgetCenter.shared.reloadAllTimelines()
    }
}
