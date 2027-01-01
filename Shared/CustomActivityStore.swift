import Foundation
import Observation
import PonumikaCore

/// Activities you added, kept in Application Support. Local only. A file that
/// cannot be read is kept under another name, never overwritten or deleted.
@MainActor @Observable
final class CustomActivityStore {
    static let shared = CustomActivityStore()

    private(set) var items: [CustomActivity] = []
    private(set) var notice: String?
    private let url: URL

    private init() {
        let dir = (try? FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                                appropriateFor: nil, create: true)) ?? FileManager.default.temporaryDirectory
        url = dir.appendingPathComponent("custom-activities.json")
        guard let data = try? Data(contentsOf: url) else {
            PlanSync.shared.push(customs: [])
            return
        }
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

    /// The list after an edit made on the Watch. Returns whether it is on disk.
    func replace(with new: [CustomActivity]) -> Bool {
        guard new != items else { return true }
        items = new
        return save()
    }

    @discardableResult
    private func save() -> Bool {
        PlanSync.shared.push(customs: items)
        do {
            try JSONEncoder().encode(items).write(to: url, options: .atomic)
            return true
        } catch {
            notice = "Could not save your activities: \(error.localizedDescription)"
            return false
        }
    }
}
