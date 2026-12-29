import Foundation
import Observation
import PonumikaCore

/// Finished runs, kept in Application Support. Local only.
@MainActor @Observable
final class HistoryStore {
    private(set) var records: [RunRecord] = []
    private(set) var notice: String?
    private let storage: HistoryStorage

    init() {
        let dir = (try? FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                                appropriateFor: nil, create: true)) ?? FileManager.default.temporaryDirectory
        storage = HistoryStorage(url: dir.appendingPathComponent("history.json"))
        switch storage.load() {
        case .records(let loaded):
            records = loaded
            WidgetSnapshotWriter.refresh(records: loaded)
        case .recovered(let backup):
            notice = "Your history file could not be read. It was kept as \(backup.lastPathComponent)."
        }
    }

    /// Saves the run if it lasted long enough to count.
    func record(_ session: RunSession, at now: Date) {
        guard let r = RunRecord.make(from: session, now: now, id: UUID().uuidString) else { return }
        records.append(r)
        do { try storage.save(records) } catch { notice = "Could not save your history: \(error.localizedDescription)" }
        WidgetSnapshotWriter.refresh(records: records)
    }
}
