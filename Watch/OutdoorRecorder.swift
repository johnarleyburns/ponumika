import CoreLocation
import Foundation
import Observation
import PonumikaCore

/// Records where an outdoor activity goes, on the Watch alone. Location runs only
/// between start and finish, and the route stays on the person's own devices and in their Apple Health.
@MainActor @Observable
final class OutdoorRecorder: NSObject {
    enum Signal { case waiting, good, denied }

    private(set) var track: RouteTrack
    private(set) var elevation: ElevationChange?
    private(set) var signal: Signal = .waiting

    let id = UUID().uuidString
    @ObservationIgnored private let activityID: String
    @ObservationIgnored private let startedAt: Date
    @ObservationIgnored private var recording = false
    @ObservationIgnored private var lastSaved = Date.distantPast
    @ObservationIgnored private let manager = CLLocationManager()

    /// Asking for background updates without the mode in Info.plist ends the app
    /// (Cladiron, builds 1353 to 1356), so the built bundle is asked first.
    private static let mayRunInBackground =
        (Bundle.main.object(forInfoDictionaryKey: "UIBackgroundModes") as? [String])?.contains("location") == true

    init(entry: CatalogEntry, startedAt: Date) {
        activityID = entry.id
        self.startedAt = startedAt
        track = RouteTrack(figureID: entry.figureID)
        super.init()
    }

    func start() {
        guard !recording else { return }
        recording = true
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.activityType = .fitness
        begin()
    }

    private func begin() {
        switch manager.authorizationStatus {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .authorizedAlways, .authorizedWhenInUse:
            if signal == .denied { signal = .waiting }
            // The wrist is down for most of a walk.
            if Self.mayRunInBackground { manager.allowsBackgroundLocationUpdates = true }
            manager.startUpdatingLocation()
        default:
            signal = .denied
        }
    }

    /// The location question has been answered, so the Health question can come next.
    var locationAnswered: Bool { manager.authorizationStatus != .notDetermined }

    func pause() { track.pause() }
    func resume(at now: Date) { track.resume(at: now.timeIntervalSince(startedAt)) }

    func currentPace(at now: Date) -> Double? {
        track.currentPace(at: now.timeIntervalSince(startedAt))
    }

    /// Stops GPS, then writes the route, then history, and only then lets go of the
    /// safety copy. Returns false when the activity was too short to keep.
    func finish(_ session: RunSession, history: HistoryStore, heart: HeartSummary?) -> Bool {
        recording = false
        manager.stopUpdatingLocation()
        if Self.mayRunInBackground { manager.allowsBackgroundLocationUpdates = false }
        elevation = track.elevation
        let now = Date()
        guard session.elapsed(at: now) >= RunRecord.minimumSeconds else {
            RouteStorage.app.clearJournal()
            return false
        }
        if track.points.count > 1 { try? RouteStorage.app.save(route: track.points, id: id) }
        // Without any position this is still a walk with a time.
        let outdoor = track.points.count > 1
            ? OutdoorSummary(distanceMeters: track.distanceMeters, elevation: elevation) : nil
        if history.record(session, at: now, id: id, outdoor: outdoor, heart: heart) { RouteStorage.app.clearJournal() }
        return true
    }

    /// The person chose to throw this one away.
    func discard() {
        recording = false
        manager.stopUpdatingLocation()
        if Self.mayRunInBackground { manager.allowsBackgroundLocationUpdates = false }
        RouteStorage.app.clearJournal()
    }

    /// A walk that was running when the app was stopped becomes a history record.
    static func recover(into history: HistoryStore) {
        let journal = RouteStorage.app.journal()
        WatchWorkout.shared.closeLeftover(journal: journal)
        guard let journal else { return }
        guard let record = journal.record else {
            RouteStorage.app.clearJournal()
            return
        }
        if journal.track.points.count > 1 {
            try? RouteStorage.app.save(route: journal.track.points, id: record.id)
        }
        if history.add(record) { RouteStorage.app.clearJournal() }
    }

    /// Every ten seconds: the climb so far and the safety copy.
    func checkpoint(_ session: RunSession, now: Date = Date()) {
        guard recording, now.timeIntervalSince(lastSaved) >= 10 else { return }
        lastSaved = now
        elevation = track.elevation
        let journal = OutdoorJournal(id: id, activityID: activityID, startedAt: startedAt,
                                     seconds: session.elapsed(at: now), track: track,
                                     savedAt: now, heart: WatchWorkout.shared.heart)
        try? RouteStorage.app.save(journal: journal)
    }

    fileprivate func add(_ fixes: [Fix]) {
        guard recording else { return }
        for f in fixes {
            track.add(RoutePoint(t: f.at.timeIntervalSince(startedAt), lat: f.lat, lon: f.lon,
                                 elevation: f.height, accuracy: f.accuracy), speed: f.speed)
        }
        if !track.points.isEmpty { signal = .good }
    }

    /// The parts of a location that matter here, safe to hand between threads.
    fileprivate struct Fix: Sendable {
        let at: Date
        let lat: Double
        let lon: Double
        let height: Double
        let accuracy: Double
        let speed: Double?
    }
}

extension OutdoorRecorder: CLLocationManagerDelegate {
    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        Task { @MainActor [weak self] in
            guard let self, self.recording, self.manager.authorizationStatus != .notDetermined else { return }
            self.begin()
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        let fixes = locations.map {
            Fix(at: $0.timestamp, lat: $0.coordinate.latitude, lon: $0.coordinate.longitude,
                height: $0.verticalAccuracy > 0 ? $0.altitude : 0, accuracy: $0.horizontalAccuracy,
                speed: $0.speed >= 0 ? $0.speed : nil)
        }
        Task { @MainActor [weak self] in self?.add(fixes) }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        // Core Location keeps trying by itself; the walk goes on without a position.
    }
}
