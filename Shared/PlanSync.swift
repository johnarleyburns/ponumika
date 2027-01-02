import Foundation
import Observation
import PonumikaCore
#if canImport(WatchConnectivity)
import WatchConnectivity
#endif

/// Sends the iPhone's schedule and your own activities to the Watch, and keeps the
/// copy the Watch received so it works offline. Finished Watch activities, with their
/// routes, and edits made on the Watch go the other way. Nothing leaves your own devices.
@MainActor @Observable
final class PlanSync: NSObject {
    static let shared = PlanSync()

    /// What the Watch shows (on the iPhone these stay empty).
    var events: [CalendarEvent] { book.events }
    var customs: [CustomActivity] { book.activities }
    private var book = PlanBook(events: [], activities: [])
    /// The iPhone's plan as last received, without this Watch's waiting edits.
    @ObservationIgnored private var sent = PlanBook(events: [], activities: [])
    @ObservationIgnored private var queue = PlanQueue()
    /// The strength exercises for the coming days.
    private(set) var strength: StrengthPlans?

    @ObservationIgnored private weak var history: HistoryStore?
    private var eventsData: Data?
    private var customsData: Data?
    private var strengthData: Data?
    private let eventsURL: URL
    private let customsURL: URL
    private let strengthURL: URL
    private let queueURL: URL

    private override init() {
        let dir = (try? FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                                appropriateFor: nil, create: true)) ?? FileManager.default.temporaryDirectory
        eventsURL = dir.appendingPathComponent("synced-events.json")
        customsURL = dir.appendingPathComponent("synced-customs.json")
        strengthURL = dir.appendingPathComponent("synced-strength.json")
        queueURL = dir.appendingPathComponent("waiting-plan-changes.json")
        super.init()
        if let d = try? Data(contentsOf: eventsURL) { sent.events = (try? JSONDecoder().decode([CalendarEvent].self, from: d)) ?? [] }
        if let d = try? Data(contentsOf: customsURL) { sent.activities = (try? JSONDecoder().decode([CustomActivity].self, from: d)) ?? [] }
        if let d = try? Data(contentsOf: strengthURL) { strength = try? JSONDecoder().decode(StrengthPlans.self, from: d) }
        if let d = try? Data(contentsOf: queueURL) { queue = PlanQueue(waiting: (try? JSONDecoder().decode([PlanChange].self, from: d)) ?? []) }
        book = queue.book(over: sent)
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

    // MARK: Finished activities, Watch to iPhone

    /// Each device's own history: the Watch sends from it, the iPhone adds to it.
    func attach(_ history: HistoryStore) {
        self.history = history
        #if os(iOS)
        takeArrivals()
        #else
        sendFinished()
        #endif
    }

    #if os(watchOS)
    /// Sends what the iPhone does not have yet. The system keeps each transfer until
    /// the iPhone is near, so a walk without the phone arrives later.
    func sendFinished() {
        guard let history, WCSession.default.activationState == .activated else { return }
        let sending = Set(WCSession.default.outstandingFileTransfers.compactMap { $0.file.metadata?["record"] as? String })
        for record in FinishedActivity.waiting(history.records, delivered: delivered, sending: sending) {
            let package = FinishedActivity(record: record, route: RouteStorage.app.route(id: record.id))
            let url = FileManager.default.temporaryDirectory.appendingPathComponent("send-\(record.id).json")
            guard let data = try? JSONEncoder().encode(package),
                  (try? data.write(to: url, options: .atomic)) != nil else { continue }
            WCSession.default.transferFile(url, metadata: ["record": record.id])
        }
    }

    /// An edit made here. It shows at once, is kept until the iPhone has it, and the
    /// system delivers it even when the iPhone is away now.
    func edit(_ kind: PlanChange.Kind) {
        let change = PlanChange(kind: kind)
        queue.add(change)
        saveQueue()
        send(change)
    }

    private func saveQueue() {
        try? JSONEncoder().encode(queue.waiting).write(to: queueURL, options: .atomic)
        book = queue.book(over: sent)
    }

    private func send(_ change: PlanChange) {
        guard WCSession.default.activationState == .activated, let data = try? JSONEncoder().encode(change) else { return }
        WCSession.default.transferUserInfo(["planChange": data, "id": change.id])
    }

    /// Edits the iPhone has not confirmed and that are not on their way. Sending one
    /// twice is harmless: the iPhone applies each only once.
    fileprivate func sendWaitingChanges() {
        let onTheirWay = Set(WCSession.default.outstandingUserInfoTransfers.compactMap { $0.userInfo["id"] as? String })
        for change in queue.waiting where !onTheirWay.contains(change.id) { send(change) }
    }

    private var delivered: Set<String> {
        Set(UserDefaults.standard.stringArray(forKey: "sync.delivered") ?? [])
    }

    fileprivate func markDelivered(_ id: String) {
        UserDefaults.standard.set(delivered.union([id]).sorted(), forKey: "sync.delivered")
    }
    #endif

    #if os(iOS)
    nonisolated fileprivate static var inbox: URL {
        let base = (try? FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                                 appropriateFor: nil, create: true)) ?? FileManager.default.temporaryDirectory
        return base.appendingPathComponent("watch-inbox", isDirectory: true)
    }

    /// Adds what arrived. Existing records are never changed, and a file stays in the
    /// inbox until its record is saved.
    fileprivate func takeArrivals() {
        guard let history else { return }
        let files = (try? FileManager.default.contentsOfDirectory(at: Self.inbox, includingPropertiesForKeys: nil)) ?? []
        for file in files {
            guard let data = try? Data(contentsOf: file),
                  let a = try? JSONDecoder().decode(FinishedActivity.self, from: data) else { continue }
            if let route = a.route, route.count > 1,
               (try? RouteStorage.app.save(route: route, id: a.record.id)) == nil { continue }
            if history.add(a.record) { try? FileManager.default.removeItem(at: file) }
        }
    }
    #endif

    #if os(iOS)
    nonisolated fileprivate static var changeInbox: URL {
        inbox.deletingLastPathComponent().appendingPathComponent("watch-plan-changes", isDirectory: true)
    }

    /// Edits made on the Watch, in the order they arrived. A file stays until its edit is
    /// saved; a second copy of an edit changes nothing.
    fileprivate func takeChanges() {
        let fm = FileManager.default
        let files = ((try? fm.contentsOfDirectory(at: Self.changeInbox, includingPropertiesForKeys: nil)) ?? [])
            .sorted { $0.lastPathComponent < $1.lastPathComponent }
        guard !files.isEmpty else { return }
        var applied = appliedChanges
        for file in files {
            guard let data = try? Data(contentsOf: file),
                  let change = try? JSONDecoder().decode(PlanChange.self, from: data) else { continue }
            if !applied.contains(change.id) {
                var plan = PlanBook(events: CalendarStore.shared.events, activities: CustomActivityStore.shared.items)
                plan.apply(change)
                guard CustomActivityStore.shared.replace(with: plan.activities),
                      CalendarStore.shared.replace(with: plan.events) else { break }
                applied.append(change.id)
                UserDefaults.standard.set(Array(applied.suffix(300)), forKey: "sync.planApplied")
            }
            try? fm.removeItem(at: file)
        }
        flush()
    }

    private var appliedChanges: [String] { UserDefaults.standard.stringArray(forKey: "sync.planApplied") ?? [] }
    #endif

    // MARK: iPhone side

    func push(events: [CalendarEvent]) {
        eventsData = try? JSONEncoder().encode(events)
        flush()
    }

    func push(customs: [CustomActivity]) {
        customsData = try? JSONEncoder().encode(customs)
        flush()
    }

    func push(strength: StrengthPlans) {
        strengthData = try? JSONEncoder().encode(strength)
        flush()
    }

    /// The Max heart rate or the weight unit changed: the Watch uses both.
    func sendSettings() { flush() }

    private func flush() {
        #if canImport(WatchConnectivity) && os(iOS)
        guard WCSession.isSupported(), WCSession.default.activationState == .activated else { return }
        var context: [String: Any] = [:]
        if let eventsData { context["events"] = eventsData }
        if let customsData { context["customs"] = customsData }
        let maxHeartRate = UserDefaults.standard.integer(forKey: "hr.max")
        if maxHeartRate > 0 { context["maxHR"] = maxHeartRate }
        if let strengthData { context["strength"] = strengthData }
        if let unit = UserDefaults.standard.string(forKey: "units.weight") { context["weightUnit"] = unit }
        for key in [CoachPrefs.goalKey, CoachPrefs.experienceKey, CoachPrefs.readyKey] {
            if let value = UserDefaults.standard.string(forKey: key) { context[key] = value }
        }
        // Only together with the plan that holds them: then the Watch can let them go.
        if eventsData != nil, customsData != nil, !appliedChanges.isEmpty { context["applied"] = appliedChanges }
        guard !context.isEmpty else { return }
        // Fails only when no Watch app is installed; the next change tries again.
        try? WCSession.default.updateApplicationContext(context)
        #endif
    }

    // MARK: Watch side

    /// What one message from the iPhone holds. A part that is missing changes nothing.
    fileprivate struct Incoming: Sendable {
        let events, customs, strength: Data?
        let maxHeartRate: Int?
        let weightUnit: String?
        let applied: [String]
        let coach: [String: String]

        init(_ context: [String: Any]) {
            events = context["events"] as? Data
            customs = context["customs"] as? Data
            strength = context["strength"] as? Data
            maxHeartRate = context["maxHR"] as? Int
            weightUnit = context["weightUnit"] as? String
            applied = context["applied"] as? [String] ?? []
            coach = context.compactMapValues { $0 as? String }.filter { $0.key.hasPrefix("coach.") }
        }
    }

    fileprivate func receive(_ new: Incoming) {
        for (key, value) in new.coach { UserDefaults.standard.set(value, forKey: key) }
        if let unit = new.weightUnit, WeightUnit(rawValue: unit) != nil { UserDefaults.standard.set(unit, forKey: "units.weight") }
        if let data = new.strength, let decoded = try? JSONDecoder().decode(StrengthPlans.self, from: data) {
            strength = decoded
            try? data.write(to: strengthURL, options: .atomic)
        }
        if let maxHeartRate = new.maxHeartRate { UserDefaults.standard.set(maxHeartRate, forKey: "hr.max") }
        if let newEvents = new.events, let decoded = try? JSONDecoder().decode([CalendarEvent].self, from: newEvents) {
            sent.events = decoded
            try? newEvents.write(to: eventsURL, options: .atomic)
        }
        if let newCustoms = new.customs, let decoded = try? JSONDecoder().decode([CustomActivity].self, from: newCustoms) {
            sent.activities = decoded
            try? newCustoms.write(to: customsURL, options: .atomic)
        }
        #if os(watchOS)
        queue.confirm(Set(new.applied))
        saveQueue()
        #endif
    }
}

#if canImport(WatchConnectivity)
extension PlanSync: WCSessionDelegate {
    nonisolated func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState,
                             error: Error?) {
        // The Watch may have missed a change while it was off: take the latest one waiting.
        #if os(watchOS)
        let waiting = PlanSync.Incoming(session.receivedApplicationContext)
        #endif
        Task { @MainActor in
            PlanSync.shared.flush()
            #if os(watchOS)
            PlanSync.shared.receive(waiting)
            PlanSync.shared.sendFinished()
            PlanSync.shared.sendWaitingChanges()
            WatchListen.shared.sendWaitingPlaces()
            WatchListen.shared.fetch()
            #else
            PlanSync.shared.takeChanges()
            #endif
        }
    }

    #if os(watchOS)
    nonisolated func session(_ session: WCSession, didFinish fileTransfer: WCSessionFileTransfer, error: Error?) {
        guard error == nil, let id = fileTransfer.file.metadata?["record"] as? String else { return }
        let sent = fileTransfer.file.fileURL
        Task { @MainActor in
            PlanSync.shared.markDelivered(id)
            try? FileManager.default.removeItem(at: sent)
        }
    }

    /// One of your own songs. The system deletes the file when this returns, so it is moved first.
    nonisolated func session(_ session: WCSession, didReceive file: WCSessionFile) {
        guard let name = file.metadata?["audioFile"] as? String, WatchDownloads.keep(file.fileURL, as: name) else { return }
        Task { @MainActor in WatchListen.shared.arrived(name) }
    }

    /// Something to listen to, or your place after listening on the iPhone.
    nonisolated func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any]) {
        let item = (userInfo["watchAudio"] as? Data).flatMap(WatchAudio.unpack)
        let heard = (userInfo["heard"] as? Data).flatMap { try? JSONDecoder().decode(HeardUpdate.self, from: $0) }
        let removed = userInfo["watchAudioRemove"] as? String
        Task { @MainActor in
            if let item { WatchListen.shared.receive(item) }
            if let heard { WatchListen.shared.adopt(heard) }
            if let removed { WatchListen.shared.remove(id: removed, tellPhone: false) }
        }
    }
    #endif

    #if os(iOS)
    /// The system deletes the file when this returns, so it is copied first.
    nonisolated func session(_ session: WCSession, didReceive file: WCSessionFile) {
        guard let id = file.metadata?["record"] as? String else { return }
        try? FileManager.default.createDirectory(at: PlanSync.inbox, withIntermediateDirectories: true)
        guard let data = try? Data(contentsOf: file.fileURL) else { return }
        try? data.write(to: PlanSync.inbox.appendingPathComponent("\(id).json"), options: .atomic)
        Task { @MainActor in PlanSync.shared.takeArrivals() }
    }
    #endif

    #if os(iOS)
    /// An edit from the Watch: written down first, then applied. Or your place after
    /// listening there.
    nonisolated func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any]) {
        if let heard = (userInfo["heard"] as? Data).flatMap({ try? JSONDecoder().decode(HeardUpdate.self, from: $0) }) {
            Task { @MainActor in BookPlayer.shared.adopt(heard) }
            return
        }
        if let gone = userInfo["watchAudioGone"] as? String {
            Task { @MainActor in WatchAudioLink.shared.forget(gone) }
            return
        }
        guard let data = userInfo["planChange"] as? Data, let id = userInfo["id"] as? String else { return }
        try? FileManager.default.createDirectory(at: PlanSync.changeInbox, withIntermediateDirectories: true)
        // The name keeps the order of arrival.
        let name = String(format: "%015.3f", Date().timeIntervalSince1970) + "-\(id).json"
        try? data.write(to: PlanSync.changeInbox.appendingPathComponent(name), options: .atomic)
        Task { @MainActor in PlanSync.shared.takeChanges() }
    }
    #endif

    nonisolated func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
        let new = PlanSync.Incoming(applicationContext)
        Task { @MainActor in PlanSync.shared.receive(new) }
    }

    #if os(iOS)
    /// The Watch measures heart rate for an exercise running here. It learns from the
    /// answer when to pause and when to stop.
    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String: Any],
                             replyHandler: @escaping ([String: Any]) -> Void) {
        let wanted = HeartRate.wanted.withLock { $0 }
        replyHandler(["active": wanted.active, "paused": wanted.paused])
        guard wanted.active, let bpm = message["bpm"] as? Int, let at = message["at"] as? Double else { return }
        Task { @MainActor in HeartRate.shared.reading(bpm: bpm, at: Date(timeIntervalSince1970: at)) }
    }

    nonisolated func sessionDidBecomeInactive(_ session: WCSession) {}
    nonisolated func sessionDidDeactivate(_ session: WCSession) { session.activate() }
    #endif
}
#endif
