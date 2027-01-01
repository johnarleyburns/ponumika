import HealthKit
import Observation
import PonumikaCore
import SwiftUI
import Synchronization
import WatchConnectivity

/// Heart rate for an exercise on the iPhone. It comes from the Bluetooth strap when one
/// is paired, otherwise from the Apple Watch, which Ponumika opens for it. With neither,
/// the exercise goes on without a number.
@MainActor @Observable
final class HeartRate {
    static let shared = HeartRate()

    /// Read on WatchConnectivity's own queue, to answer the Watch at once: is an exercise
    /// that wants heart rate running, and is it paused? False again after a restart.
    struct Wanted: Sendable { var active = false; var paused = false }
    nonisolated static let wanted = Mutex(Wanted())

    private(set) var tally = HeartTally()
    private var running = false
    @ObservationIgnored private let store = HKHealthStore()

    private static var maxHeartRate: Int {
        let set = UserDefaults.standard.integer(forKey: "hr.max")
        return set > 0 ? set : HeartZones.defaultMax
    }

    static func zone(_ bpm: Int) -> Int? { HeartZones.zone(bpm: bpm, max: maxHeartRate) }

    func begin(_ entry: CatalogEntry) {
        guard entry.group == .exercise, !running else { return }
        running = true
        tally = HeartTally()
        #if DEBUG
        let shown = UserDefaults.standard.integer(forKey: "shot.heart")
        if shown > 0 { reading(bpm: shown, at: Date()); return }
        if UserDefaults.standard.string(forKey: "shot.run") != nil { return }
        #endif
        if HeartStrap.shared.isPaired {
            HeartStrap.shared.connect()
        } else {
            openWatch(entry)
        }
    }

    private func openWatch(_ entry: CatalogEntry) {
        guard UserDefaults.standard.object(forKey: "hr.watch") as? Bool ?? true,
              HKHealthStore.isHealthDataAvailable(), WCSession.isSupported(),
              WCSession.default.isPaired, WCSession.default.isWatchAppInstalled else { return }
        Self.wanted.withLock { $0 = Wanted(active: true) }
        Task {
            // Asked once; the Watch uses the same answer.
            try? await store.requestAuthorization(toShare: HealthTypes.share, read: HealthTypes.read)
            guard running else { return }
            store.startWatchApp(with: HealthTypes.configuration(for: entry, outdoor: false)) { @Sendable _, _ in
                // A Watch that is off or off the wrist: no number, nothing to undo.
            }
        }
    }

    func setPaused(_ paused: Bool) {
        tally.setPaused(paused)
        Self.wanted.withLock { $0.paused = paused }
    }

    func reading(bpm: Int, at: Date) {
        guard running else { return }
        tally.add(bpm: bpm, at: at, max: Self.maxHeartRate)
    }

    /// Stops measuring (the Watch stops when it next asks, within seconds) and returns
    /// what was measured.
    @discardableResult
    func finish() -> HeartSummary? {
        guard running else { return nil }
        running = false
        Self.wanted.withLock { $0 = Wanted() }
        HeartStrap.shared.disconnect()
        return tally.summary
    }
}

/// The number under the figure, as in the prototype. Nothing when there is none.
struct HeartLine: View {
    let now: Date
    let tokens: Tokens

    var body: some View {
        if let bpm = HeartRate.shared.tally.bpm(at: now) {
            let zone = HeartRate.zone(bpm)
            HStack(alignment: .firstTextBaseline, spacing: Space.s1) {
                Image(systemName: "heart.fill").font(tokens.body).accessibilityHidden(true)
                Text("\(bpm)").font(tokens.title).monospacedDigit()
                Text("bpm").font(tokens.body).foregroundStyle(.secondary)
                if let zone { Text("· Z\(zone)").font(tokens.body).foregroundStyle(.secondary) }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Heart rate")
            .accessibilityValue("\(bpm) beats per minute" + (zone.map { ", zone \($0), \(HeartZones.names[$0 - 1])" } ?? ""))
        }
    }
}

extension View {
    /// Measures heart rate for as long as this exercise is on screen.
    func heartRate(_ entry: CatalogEntry, paused: Bool) -> some View {
        onAppear { HeartRate.shared.begin(entry) }
            .onChange(of: paused) { _, now in HeartRate.shared.setPaused(now) }
            .onDisappear { HeartRate.shared.finish() }
    }
}
