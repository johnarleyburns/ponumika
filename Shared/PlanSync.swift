import Foundation
import Observation
import PonumikaCore
#if canImport(WatchConnectivity)
import WatchConnectivity
#endif

/// Sends the iPhone's schedule and your own activities to the Watch, and keeps the
/// copy the Watch received so it works offline. Only the plan moves; history stays
/// where it was made. Nothing leaves your own devices.
@MainActor @Observable
final class PlanSync: NSObject {
    static let shared = PlanSync()

    /// What the Watch shows (on the iPhone these stay empty).
    private(set) var events: [CalendarEvent] = []
    private(set) var customs: [CustomActivity] = []

    private var eventsData: Data?
    private var customsData: Data?
    private let eventsURL: URL
    private let customsURL: URL

    private override init() {
        let dir = (try? FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                                appropriateFor: nil, create: true)) ?? FileManager.default.temporaryDirectory
        eventsURL = dir.appendingPathComponent("synced-events.json")
        customsURL = dir.appendingPathComponent("synced-customs.json")
        super.init()
        if let d = try? Data(contentsOf: eventsURL) { events = (try? JSONDecoder().decode([CalendarEvent].self, from: d)) ?? [] }
        if let d = try? Data(contentsOf: customsURL) { customs = (try? JSONDecoder().decode([CustomActivity].self, from: d)) ?? [] }
        #if canImport(WatchConnectivity)
        if WCSession.isSupported() {
            WCSession.default.delegate = self
            WCSession.default.activate()
        }
        #endif
    }

    func entry(id: String) -> CatalogEntry? {
        ActivityCatalog.entry(id: id) ?? customs.first { $0.id == id }?.entry
    }

    // MARK: iPhone side

    func push(events: [CalendarEvent]) {
        eventsData = try? JSONEncoder().encode(events)
        flush()
    }

    func push(customs: [CustomActivity]) {
        customsData = try? JSONEncoder().encode(customs)
        flush()
    }

    private func flush() {
        #if canImport(WatchConnectivity) && os(iOS)
        guard WCSession.isSupported(), WCSession.default.activationState == .activated else { return }
        var context: [String: Any] = [:]
        if let eventsData { context["events"] = eventsData }
        if let customsData { context["customs"] = customsData }
        guard !context.isEmpty else { return }
        // Fails only when no Watch app is installed; the next change tries again.
        try? WCSession.default.updateApplicationContext(context)
        #endif
    }

    // MARK: Watch side

    fileprivate func receive(events newEvents: Data?, customs newCustoms: Data?) {
        if let newEvents, let decoded = try? JSONDecoder().decode([CalendarEvent].self, from: newEvents) {
            events = decoded
            try? newEvents.write(to: eventsURL, options: .atomic)
        }
        if let newCustoms, let decoded = try? JSONDecoder().decode([CustomActivity].self, from: newCustoms) {
            customs = decoded
            try? newCustoms.write(to: customsURL, options: .atomic)
        }
    }
}

#if canImport(WatchConnectivity)
extension PlanSync: WCSessionDelegate {
    nonisolated func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState,
                             error: Error?) {
        // The Watch may have missed a change while it was off: take the latest one waiting.
        let waiting = session.receivedApplicationContext
        let e = waiting["events"] as? Data
        let c = waiting["customs"] as? Data
        Task { @MainActor in
            PlanSync.shared.flush()
            PlanSync.shared.receive(events: e, customs: c)
        }
    }

    nonisolated func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
        let e = applicationContext["events"] as? Data
        let c = applicationContext["customs"] as? Data
        Task { @MainActor in PlanSync.shared.receive(events: e, customs: c) }
    }

    #if os(iOS)
    nonisolated func sessionDidBecomeInactive(_ session: WCSession) {}
    nonisolated func sessionDidDeactivate(_ session: WCSession) { session.activate() }
    #endif
}
#endif
