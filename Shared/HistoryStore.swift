import Foundation
import Observation
import PonumikaCore

/// Finished runs, kept in Application Support. Local only.
@MainActor @Observable
final class HistoryStore {
    private(set) var records: [RunRecord] = []
    private(set) var notice: String?
    private let storage: HistoryStorage
    private let journal: RunJournal

    init() {
        let dir = (try? FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                                appropriateFor: nil, create: true)) ?? FileManager.default.temporaryDirectory
        storage = HistoryStorage(url: dir.appendingPathComponent("history.json"))
        journal = RunJournal(url: dir.appendingPathComponent("run-in-progress.json"))
        switch storage.load() {
        case .records(let loaded):
            records = loaded
            WidgetSnapshotWriter.refresh(records: loaded)
        case .recovered(let backup):
            notice = "Your history file could not be read. It was kept as \(backup.lastPathComponent)."
        }
        // A strength session that was running when the app was stopped.
        journal.recover { add($0) }
    }

    /// Saves the run if it lasted long enough to count, or has logged sets.
    @discardableResult
    func record(_ session: RunSession, at now: Date, id: String = UUID().uuidString,
                outdoor: OutdoorSummary? = nil, heart: HeartSummary? = nil,
                strength: [LoggedExercise]? = nil) -> Bool {
        guard let r = RunRecord.make(from: session, now: now, id: id, outdoor: outdoor, heart: heart,
                                        strength: strength) else { return false }
        return add(r)
    }

    /// The safety copy of a session in progress, renewed after every set.
    func checkpoint(_ session: RunSession, at now: Date, id: String, strength: [LoggedExercise]) {
        guard let r = RunRecord.make(from: session, now: now, id: id, strength: strength) else { return }
        try? journal.save(r)
    }

    /// The session in progress is in history, or was discarded on purpose.
    func clearCheckpoint() { journal.clear() }

    /// Adds imported sessions in one save. Returns whether they are on disk.
    func add(contentsOf new: [RunRecord]) -> Bool {
        let known = Set(records.map(\.id))
        let before = records
        records.append(contentsOf: new.filter { !known.contains($0.id) })
        do {
            try storage.save(records)
            WidgetSnapshotWriter.refresh(records: records)
            return true
        } catch {
            records = before
            return false
        }
    }

    /// Adds a finished record once; a second copy of the same one changes nothing.
    /// Returns whether history on disk now holds it.
    @discardableResult
    func add(_ r: RunRecord) -> Bool {
        guard !records.contains(where: { $0.id == r.id }) else { return true }
        records.append(r)
        defer { WidgetSnapshotWriter.refresh(records: records) }
        do {
            try storage.save(records)
            return true
        } catch {
            notice = "Could not save your history: \(error.localizedDescription)"
            return false
        }
    }
}
