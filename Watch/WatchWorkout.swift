import CoreLocation
import HealthKit
import Observation
import PonumikaCore
import SwiftUI

/// The Apple Health side of an exercise on the Watch: live heart rate, a workout in
/// Health (with its route), and the background time that keeps the app running with
/// the wrist down. All of it is optional: refused, the activity goes on without it.
///
/// HealthKit calls its delegates on its own queues. Every witness is `nonisolated`
/// and hops to the main actor itself; main-actor witnesses trap (learned in Cladiron).
@MainActor @Observable
final class WatchWorkout: NSObject {
    /// One Watch, one workout at a time.
    static let shared = WatchWorkout()

    /// Average and highest so far; kept after the end for the summary.
    private(set) var heart: HeartSummary?
    /// Active kilocalories so far, as Health counts them.
    private(set) var energy: Int?
    private var latest: (bpm: Int, at: Date)?
    @ObservationIgnored private var zones = ZoneClock()

    @ObservationIgnored private let store = HKHealthStore()
    @ObservationIgnored private var session: HKWorkoutSession?
    @ObservationIgnored private var builder: HKLiveWorkoutBuilder?
    @ObservationIgnored private var startedAt: Date?
    /// Bumped by every begin and finish, so a late permission answer starts nothing.
    @ObservationIgnored private var generation = 0
    @ObservationIgnored private var wantsPause = false

    private static var shareTypes: Set<HKSampleType> {
        [HKObjectType.workoutType(), HKSeriesType.workoutRoute(), HKQuantityType(.activeEnergyBurned),
         HKQuantityType(.distanceWalkingRunning), HKQuantityType(.distanceCycling)]
    }

    private static var readTypes: Set<HKObjectType> {
        [HKQuantityType(.heartRate), HKQuantityType(.activeEnergyBurned),
         HKQuantityType(.distanceWalkingRunning), HKQuantityType(.distanceCycling)]
    }

    /// Set on the iPhone (Preferences) and sent over with the plan.
    static var maxHeartRate: Int {
        let set = UserDefaults.standard.integer(forKey: "hr.max")
        return set > 0 ? set : HeartZones.defaultMax
    }

    /// Beats per minute, or nil when the last reading is too old to show.
    func bpm(at now: Date) -> Int? {
        guard let latest, now.timeIntervalSince(latest.at) < 30 else { return nil }
        return latest.bpm
    }

    /// Starts for exercise only; chores, focus and rest stay plain timers.
    func begin(_ entry: CatalogEntry, outdoor: Bool) {
        guard entry.group == .exercise, session == nil, HKHealthStore.isHealthDataAvailable() else { return }
        heart = nil
        energy = nil
        latest = nil
        zones = ZoneClock()
        wantsPause = false
        generation += 1
        let mine = generation
        let configuration = HKWorkoutConfiguration()
        configuration.activityType = Self.activityType(entry.figureID)
        configuration.locationType = outdoor ? .outdoor : .indoor
        if configuration.activityType == .swimming {
            // A pool needs a length. Swim distance is not saved, so this one is never shown.
            configuration.swimmingLocationType = .pool
            configuration.lapLength = HKQuantity(unit: .meter(), doubleValue: 25)
        }
        Task {
            try? await store.requestAuthorization(toShare: Self.shareTypes, read: Self.readTypes)
            guard mine == generation, session == nil else { return }
            start(configuration)
        }
    }

    private func start(_ configuration: HKWorkoutConfiguration) {
        guard let s = try? HKWorkoutSession(healthStore: store, configuration: configuration) else { return }
        let b = s.associatedWorkoutBuilder()
        b.dataSource = HKLiveWorkoutDataSource(healthStore: store, workoutConfiguration: configuration)
        b.delegate = self
        s.delegate = self
        session = s
        builder = b
        let now = Date()
        startedAt = now
        s.startActivity(with: now)
        b.beginCollection(withStart: now) { @Sendable _, _ in
            // Without permission to save, the session still measures; nothing to undo.
        }
        if wantsPause { s.pause() }
    }

    func pause() {
        wantsPause = true
        zones.pause()
        session?.pause()
    }

    func resume() {
        wantsPause = false
        session?.resume()
    }

    /// Ends the session and saves it to Health, or drops it when it was an accident.
    func finish(save: Bool, route: [CLLocation] = []) {
        generation += 1
        latest = nil
        guard let s = session, let b = builder else { return }
        session = nil
        builder = nil
        Self.close(s, b, store: store, save: save, end: Date(), route: route)
    }

    /// For screens without their own rule: under a minute is a tap by accident.
    func finish() {
        finish(save: Date().timeIntervalSince(startedAt ?? Date()) >= Double(RunRecord.minimumSeconds))
    }

    private static func close(_ s: HKWorkoutSession, _ b: HKLiveWorkoutBuilder, store: HKHealthStore,
                              save: Bool, end: Date, route: [CLLocation]) {
        b.endCollection(withEnd: end) { @Sendable _, _ in
            guard save else {
                b.discardWorkout()
                return
            }
            b.finishWorkout { @Sendable workout, _ in
                guard let workout, route.count > 1 else { return }
                let routeBuilder = HKWorkoutRouteBuilder(healthStore: store, device: nil)
                routeBuilder.insertRouteData(route) { @Sendable inserted, _ in
                    guard inserted else { return }
                    routeBuilder.finishRoute(with: workout, metadata: nil) { @Sendable _, _ in }
                }
            }
        }
        // Always end it, or it records for hours with nobody watching.
        s.end()
    }

    /// Health keeps a session alive when the app is stopped. At launch it is saved up
    /// to where the activity was last seen, and ended.
    func closeLeftover(journal: OutdoorJournal?) {
        let route = journal.map { Self.locations($0.track.points, startedAt: $0.startedAt) } ?? []
        let lastSeen = journal?.savedAt
        store.recoverActiveWorkoutSession { @Sendable [weak self] recovered, _ in
            guard let recovered else { return }
            Task { @MainActor [weak self] in
                guard let self, self.session == nil, recovered.state != .ended else { return }
                Self.close(recovered, recovered.associatedWorkoutBuilder(), store: self.store, save: true,
                           end: lastSeen ?? Date(), route: route)
            }
        }
    }

    static func locations(_ points: [RoutePoint], startedAt: Date) -> [CLLocation] {
        points.map {
            CLLocation(coordinate: CLLocationCoordinate2D(latitude: $0.lat, longitude: $0.lon),
                       altitude: $0.elevation, horizontalAccuracy: $0.accuracy,
                       verticalAccuracy: $0.elevation == 0 ? -1 : 10,
                       timestamp: startedAt.addingTimeInterval($0.t))
        }
    }

    private static func activityType(_ figureID: String) -> HKWorkoutActivityType {
        switch figureID {
        case "walk": .walking
        case "run": .running
        case "cyc": .cycling
        case "row": .rowing
        case "swim": .swimming
        case "ell": .elliptical
        case "stairs": .stairClimbing
        case "str": .traditionalStrengthTraining
        case "box": .boxing
        case "dance": .cardioDance
        case "yoga": .yoga
        default: .other
        }
    }

    fileprivate func apply(bpm: Int, at: Date, average: Int, highest: Int, from id: ObjectIdentifier) {
        guard builder.map(ObjectIdentifier.init) == id else { return }
        latest = (bpm, at)
        if !wantsPause { zones.add(bpm: bpm, at: at, max: Self.maxHeartRate) }
        heart = HeartSummary(average: average, highest: highest, zones: zones.whole)
    }

    fileprivate func apply(energy burned: Int, from id: ObjectIdentifier) {
        guard builder.map(ObjectIdentifier.init) == id else { return }
        energy = burned
    }

    fileprivate func ended(_ id: ObjectIdentifier) {
        // Another app took over the workout, or the system stopped it.
        guard session.map(ObjectIdentifier.init) == id else { return }
        finish()
    }
}

extension WatchWorkout: HKWorkoutSessionDelegate {
    nonisolated func workoutSession(_ workoutSession: HKWorkoutSession, didChangeTo toState: HKWorkoutSessionState,
                                    from fromState: HKWorkoutSessionState, date: Date) {
        guard toState == .ended || toState == .stopped else { return }
        let id = ObjectIdentifier(workoutSession)
        Task { @MainActor [weak self] in self?.ended(id) }
    }

    nonisolated func workoutSession(_ workoutSession: HKWorkoutSession, didFailWithError error: Error) {
        let id = ObjectIdentifier(workoutSession)
        Task { @MainActor [weak self] in self?.ended(id) }
    }
}

extension WatchWorkout: HKLiveWorkoutBuilderDelegate {
    nonisolated func workoutBuilder(_ workoutBuilder: HKLiveWorkoutBuilder,
                                    didCollectDataOf collectedTypes: Set<HKSampleType>) {
        let energyType = HKQuantityType(.activeEnergyBurned)
        if collectedTypes.contains(energyType),
           let burned = workoutBuilder.statistics(for: energyType)?.sumQuantity()?.doubleValue(for: .kilocalorie()) {
            let id = ObjectIdentifier(workoutBuilder)
            Task { @MainActor [weak self] in self?.apply(energy: Int(burned.rounded()), from: id) }
        }
        let type = HKQuantityType(.heartRate)
        let perMinute = HKUnit.count().unitDivided(by: .minute())
        guard collectedTypes.contains(type), let stats = workoutBuilder.statistics(for: type),
              let now = stats.mostRecentQuantity()?.doubleValue(for: perMinute) else { return }
        let at = stats.mostRecentQuantityDateInterval()?.end ?? Date()
        let average = stats.averageQuantity()?.doubleValue(for: perMinute) ?? now
        let highest = stats.maximumQuantity()?.doubleValue(for: perMinute) ?? now
        let id = ObjectIdentifier(workoutBuilder)
        Task { @MainActor [weak self] in
            self?.apply(bpm: Int(now.rounded()), at: at, average: Int(average.rounded()),
                        highest: Int(highest.rounded()), from: id)
        }
    }

    nonisolated func workoutBuilderDidCollectEvent(_ workoutBuilder: HKLiveWorkoutBuilder) {}
}

/// Heart rate as a plain number (docs/DESIGN_SYSTEM.md). Nothing when there is none.
struct HeartRateLine: View {
    let now: Date
    let tokens: Tokens

    var body: some View {
        if let bpm = WatchWorkout.shared.bpm(at: now) {
            let zone = HeartZones.zone(bpm: bpm, max: WatchWorkout.maxHeartRate)
            HStack(spacing: Space.s1) {
                Image(systemName: "heart.fill").accessibilityHidden(true)
                Text("\(bpm)").monospacedDigit()
                if let zone { Text("Z\(zone)") }
            }
            .font(tokens.captionStrong)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Heart rate")
            .accessibilityValue("\(bpm) beats per minute" + (zone.map { ", zone \($0), \(HeartZones.names[$0 - 1])" } ?? ""))
        }
    }
}

extension View {
    /// Runs the Health workout for as long as this exercise is on screen. `isOver` ends
    /// it when a timed activity is done, even if nobody presses the check.
    func healthWorkout(_ entry: CatalogEntry, paused: Bool, isOver: @escaping @MainActor () -> Bool) -> some View {
        modifier(HealthWorkoutModifier(entry: entry, paused: paused, isOver: isOver))
    }
}

private struct HealthWorkoutModifier: ViewModifier {
    let entry: CatalogEntry
    let paused: Bool
    let isOver: @MainActor () -> Bool
    /// A forgotten workout stops measuring after this long.
    private static let longest: TimeInterval = 6 * 3600

    func body(content: Content) -> some View {
        content
            .task {
                let workout = WatchWorkout.shared
                workout.begin(entry, outdoor: false)
                let start = Date()
                while !Task.isCancelled {
                    try? await Task.sleep(for: .seconds(5))
                    if isOver() || Date().timeIntervalSince(start) > Self.longest {
                        workout.finish()
                        return
                    }
                }
            }
            .onChange(of: paused) { _, now in
                if now { WatchWorkout.shared.pause() } else { WatchWorkout.shared.resume() }
            }
            .onDisappear { WatchWorkout.shared.finish() }
    }
}
