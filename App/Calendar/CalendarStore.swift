import Foundation
import Observation
import PonumikaCore

/// The schedule, kept in Application Support. Local only: no accounts, no
/// server. If the file cannot be read it is set aside and `recoveredNotice`
/// tells the person; nothing is deleted.
@MainActor @Observable
final class CalendarStore {
    /// One store for the calendar page and for edits that arrive from the Watch.
    static let shared = CalendarStore()

    private(set) var events: [CalendarEvent] = []
    private(set) var recoveredNotice: String?
    private let storage: CalendarStorage

    private init() {
        let dir = (try? FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                                appropriateFor: nil, create: true)) ?? FileManager.default.temporaryDirectory
        storage = CalendarStorage(url: dir.appendingPathComponent("schedule.json"))
        switch storage.load() {
        case .events(let loaded):
            events = loaded
            WidgetSnapshotWriter.refresh(events: loaded)
            PlanSync.shared.push(events: loaded)
        case .recovered(let backup):
            recoveredNotice = "Your schedule file could not be read. It was kept as \(backup.lastPathComponent)."
        }
    }

    func add(_ event: CalendarEvent) {
        events.append(event)
        persist()
    }

    /// Replace an event in place (same id). For a repeating event this changes the whole series.
    func update(_ event: CalendarEvent) {
        guard let i = events.firstIndex(where: { $0.id == event.id }) else { return }
        events[i] = event
        persist()
    }

    func remove(eventID: String, on day: ISODay) {
        events = CalendarPlan.removing(day: day, eventID: eventID, from: events)
        persist()
    }

    /// Every day of a repeating event.
    func removeAll(eventID: String) {
        events.removeAll { $0.id == eventID }
        persist()
    }

    /// The schedule after an edit made on the Watch. Returns whether it is on disk.
    func replace(with new: [CalendarEvent]) -> Bool {
        guard new != events else { return true }
        events = new
        return persist()
    }

    @discardableResult
    private func persist() -> Bool {
        let snapshot = events
        PlanSync.shared.push(events: snapshot)
        Task { await ReminderScheduler.sync(events: snapshot) }
        WidgetSnapshotWriter.refresh(events: snapshot)
        do {
            try storage.save(events)
            return true
        } catch {
            recoveredNotice = "Could not save your schedule: \(error.localizedDescription)"
            return false
        }
    }
}
