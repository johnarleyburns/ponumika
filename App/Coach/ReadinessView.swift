import HealthKit
import Observation
import PonumikaCore
import SwiftUI

/// Last night and your usual, from Apple Health. Shown as numbers; the check-in decides.
@MainActor @Observable
final class HealthSignals {
    struct Signal: Identifiable {
        let id: String
        let now: String
        let usual: String?
    }

    private(set) var signals: [Signal] = []
    private(set) var hasLooked = false
    @ObservationIgnored private let store = HKHealthStore()

    func load() async {
        guard HKHealthStore.isHealthDataAvailable() else { hasLooked = true; return }
        let resting = HKQuantityType(.restingHeartRate), hrv = HKQuantityType(.heartRateVariabilitySDNN)
        let sleep = HKCategoryType(.sleepAnalysis)
        try? await store.requestAuthorization(toShare: [], read: [resting, hrv, sleep])
        var out: [Signal] = []
        if let s = await quantity(resting, unit: .count().unitDivided(by: .minute()), name: "Resting heart rate", suffix: "bpm") { out.append(s) }
        if let s = await quantity(hrv, unit: .secondUnit(with: .milli), name: "Heart rate variability", suffix: "ms") { out.append(s) }
        if let s = await lastNight(sleep) { out.append(s) }
        signals = out
        hasLooked = true
    }

    private func average(_ type: HKQuantityType, _ unit: HKUnit, from: Date, to: Date) async -> Double? {
        let query = HKStatisticsQueryDescriptor(
            predicate: .quantitySample(type: type, predicate: HKQuery.predicateForSamples(withStart: from, end: to)),
            options: .discreteAverage)
        return try? await query.result(for: store)?.averageQuantity()?.doubleValue(for: unit)
    }

    /// The last day against the seven before it.
    private func quantity(_ type: HKQuantityType, unit: HKUnit, name: String, suffix: String) async -> Signal? {
        let now = Date(), day = now.addingTimeInterval(-86_400)
        guard let latest = await average(type, unit, from: day, to: now) else { return nil }
        let usual = await average(type, unit, from: day.addingTimeInterval(-7 * 86_400), to: day)
        return Signal(id: name, now: "\(Int(latest.rounded())) \(suffix)", usual: usual.map { "usually \(Int($0.rounded()))" })
    }

    private func lastNight(_ type: HKCategoryType) async -> Signal? {
        let today = Calendar.current.startOfDay(for: Date())
        let range = HKQuery.predicateForSamples(withStart: today.addingTimeInterval(-6 * 3600), end: Date())
        let query = HKSampleQueryDescriptor(predicates: [.categorySample(type: type, predicate: range)], sortDescriptors: [SortDescriptor(\.startDate)])
        guard let samples = try? await query.result(for: store) else { return nil }
        let asleep = Set(HKCategoryValueSleepAnalysis.allAsleepValues.map(\.rawValue))
        // Two sources can cover the same minutes: count each minute once.
        var total = 0.0
        var end = Date.distantPast
        for s in samples where asleep.contains(s.value) && s.endDate > end {
            total += s.endDate.timeIntervalSince(max(end, s.startDate))
            end = s.endDate
        }
        guard total > 0 else { return nil }
        return Signal(id: "Sleep last night", now: DurationText.short(seconds: Int(total)), usual: nil)
    }
}

struct ReadinessView: View {
    @AppStorage(CoachPrefs.readyKey) private var ready = ""
    @AppStorage("coach.health") private var usesHealth = false
    @State private var health = HealthSignals()

    private var today: Readiness? { CoachPrefs.readiness(from: ready) }

    var body: some View {
        withTokens { tk in
            List {
                Section {
                    Picker("How you feel", selection: Binding(get: { today?.feeling ?? 0 }, set: { set($0) })) {
                        ForEach(1...5, id: \.self) { Text("\($0)").tag($0) }
                    }
                    .pickerStyle(.segmented)
                    LabeledContent("Readiness") { Text(today?.title ?? "No check-in yet").font(tk.bodyStrong) }
                    if today != nil { Button("Clear") { ready = ""; PlanSync.shared.sendSettings() } }
                } header: {
                    Text("How do you feel today?")
                } footer: {
                    Text("1 is worn out, 5 is great. A low day makes the suggestion on Today gentler. A high day never forces a hard one. It counts for today only.")
                }
                Section {
                    Toggle("Show Apple Health", isOn: $usesHealth)
                    if usesHealth {
                        ForEach(health.signals) { s in
                            LabeledContent(s.id) {
                                VStack(alignment: .trailing, spacing: 0) {
                                    Text(s.now).monospacedDigit()
                                    if let usual = s.usual { Text(usual).font(tk.caption).foregroundStyle(.secondary).monospacedDigit() }
                                }
                            }
                        }
                        if health.hasLooked, health.signals.isEmpty {
                            Text("Nothing to show. Health may have no recent data, or Ponumika may not read it.").foregroundStyle(.secondary)
                        }
                    }
                } footer: {
                    Text("Resting heart rate, heart rate variability and sleep, read on this device only. They are here to help you answer; the coach goes by your answer.")
                }
            }
            .font(tk.body)
            .navigationTitle("Readiness")
            .task(id: usesHealth) { if usesHealth { await health.load() } }
        }
    }

    private func set(_ n: Int) {
        guard n > 0 else { return }
        ready = CoachPrefs.text(feeling: n)
        PlanSync.shared.sendSettings()
    }
}
