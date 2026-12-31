import Foundation
import Observation
import PonumikaCore

/// Activities you added, kept in Application Support. Local only. A file that
/// cannot be read is kept under another name, never overwritten or deleted.
@MainActor @Observable
final class CustomActivityStore {
    private(set) var items: [CustomActivity] = []
    private(set) var notice: String?
    private let url: URL

    init() {
        let dir = (try? FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                                appropriateFor: nil, create: true)) ?? FileManager.default.temporaryDirectory
        url = dir.appendingPathComponent("custom-activities.json")
        guard let data = try? Data(contentsOf: url) else { return }
        if let loaded = try? JSONDecoder().decode([CustomActivity].self, from: data) {
            items = loaded
            PlanSync.shared.push(customs: loaded)
        } else {
            let backup = dir.appendingPathComponent("custom-activities.unreadable.json")
            try? FileManager.default.moveItem(at: url, to: backup)
            notice = "Your activities file could not be read. It was kept as \(backup.lastPathComponent)."
        }
    }

    func entry(id: String) -> CatalogEntry? { items.first { $0.id == id }?.entry }

    func custom(id: String) -> CustomActivity? { items.first { $0.id == id } }

    func add(_ activity: CustomActivity) {
        items.append(activity)
        save()
    }

    func remove(id: String) {
        items.removeAll { $0.id == id }
        save()
    }

    private func save() {
        PlanSync.shared.push(customs: items)
        do { try JSONEncoder().encode(items).write(to: url, options: .atomic) }
        catch { notice = "Could not save your activities: \(error.localizedDescription)" }
    }
}
