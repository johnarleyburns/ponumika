import SwiftUI
import PonumikaCore

/// The rounds chosen last time.
enum BoxingStore {
    private static let key = "boxing.settings"

    static func load() -> BoxingSettings {
        UserDefaults.standard.data(forKey: key)
            .flatMap { try? JSONDecoder().decode(BoxingSettings.self, from: $0) }?.clamped() ?? BoxingSettings()
    }

    static func save(_ s: BoxingSettings) {
        if let data = try? JSONEncoder().encode(s) { UserDefaults.standard.set(data, forKey: key) }
    }
}

/// Boxing, as in the prototype: starts at once with your rounds. Figure, round, clock,
/// what to do, what is next, Pause and End. The setup page is behind "More options".
struct BoxingFlowView: View {
    let plan: RunPlan
    let history: HistoryStore
    @State private var settings: BoxingSettings
    @State private var session: RunSession?
    @State private var summary: Int?
    @State private var heart: HeartSummary?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(plan: RunPlan, history: HistoryStore, skipSetup: Bool = false) {
        self.plan = plan
        self.history = history
        let saved = BoxingStore.load()
        _settings = State(initialValue: saved)
        _session = State(initialValue: skipSetup && BoxingPlan.totalRounds(saved) > 0
            ? Self.newSession(plan.entry.id, saved) : nil)
    }

    private static func newSession(_ id: String, _ s: BoxingSettings) -> RunSession {
        RunSession(activityID: id, duration: .fixed(seconds: BoxingPlan.totalSeconds(s)), startedAt: Date())
    }

    private func begin() {
        settings = settings.clamped()
        BoxingStore.save(settings)
        session = Self.newSession(plan.entry.id, settings)
    }

    var body: some View {
        withTokens { tk in
            Group {
                if let summary {
                    RunSummary(entry: plan.entry, seconds: summary, heart: heart, records: history.records, tokens: tk) { dismiss() }
                } else if let session {
                    run(session, tk).onAppear { SoundPlayer.shared.play(.start, activityID: plan.entry.id) }
                        .heartRate(plan.entry, paused: session.state == .paused)
                } else {
                    setup(tk)
                }
            }
            .runPage(tk)
        }
    }

    // MARK: Setup

    private func setup(_ tk: Tokens) -> some View {
        VStack(spacing: Space.s3) {
            Text("Boxing").font(tk.title).padding(.top, Space.s4)
            Picker("Routine", selection: $settings.kind) {
                ForEach(BoxingRoutineKind.allCases, id: \.self) { Text($0.title).tag($0) }
            }
            .pickerStyle(.segmented)
            Text("\(BoxingPlan.totalRounds(settings)) rounds · \(BoxingPlan.totalSeconds(settings) / 60) min · "
                 + settings.rounds.map(String.init).joined(separator: "/"))
                .font(tk.caption).foregroundStyle(.secondary)
            List {
                Section("Rounds") {
                    Picker("Round time", selection: $settings.roundSeconds) {
                        ForEach([120, 180], id: \.self) { Text("\($0 / 60) min").tag($0) }
                    }
                    Stepper("Round: \(label(settings.roundSeconds))", value: $settings.roundSeconds,
                            in: BoxingSettings.roundRange, step: 15)
                    Picker("Rest", selection: $settings.restSeconds) {
                        ForEach([30, 60], id: \.self) { Text("\($0) s").tag($0) }
                    }
                    Stepper("Rest: \(label(settings.restSeconds))", value: $settings.restSeconds,
                            in: BoxingSettings.restRange, step: 5)
                    Stepper("Warm-up: \(label(settings.warmUpSeconds))", value: $settings.warmUpSeconds,
                            in: BoxingSettings.warmRange, step: 60)
                    Stepper("Cool-down: \(label(settings.coolDownSeconds))", value: $settings.coolDownSeconds,
                            in: BoxingSettings.warmRange, step: 60)
                }
                if settings.kind == .custom {
                    Section("Sections") {
                        ForEach(BoxingSection.allCases, id: \.self) { s in
                            Stepper("\(s.title): \(settings.customRounds[s.rawValue])",
                                    value: $settings.customRounds[s.rawValue], in: 0...12)
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            AccentButton(title: "Start", tokens: tk, enabled: BoxingPlan.totalRounds(settings) > 0) { begin() }
            PlainAction(title: "Close", tokens: tk) { dismiss() }
        }
    }

    private func label(_ seconds: Int) -> String {
        seconds == 0 ? "Off" : seconds % 60 == 0 ? "\(seconds / 60) min" : seconds >= 60 ? "\(seconds / 60):" + String(format: "%02d", seconds % 60) : "\(seconds) s"
    }

    // MARK: Run

    private func run(_ session: RunSession, _ tk: Tokens) -> some View {
        let steps = BoxingPlan.steps(settings)
        let total = max(1, BoxingPlan.totalSeconds(settings))
        return TimelineView(.animation(minimumInterval: reduceMotion ? 0.25 : 1.0 / 15)) { ctx in
            let elapsed = session.elapsed(at: ctx.date)
            let step = BoxingPlan.step(at: elapsed, in: steps)
            let over = session.isComplete(at: ctx.date)
            let left = max(0, (step?.endSecond ?? 0) - elapsed)
            let next = step.flatMap { s in steps.first { $0.startSecond >= s.endSecond } }
            VStack(spacing: Space.s3) {
                RunTopBar(progress: Double(elapsed) / Double(total), tokens: tk, back: finish) {
                    Text(ClockText.text(seconds: max(0, total - elapsed))).accessibilityLabel("Time left in all")
                }
                SceneCard(entry: plan.entry, seconds: session.elapsedExact(at: ctx.date), tokens: tk)
                HeartLine(now: ctx.date, tokens: tk)
                Text(heading(step)).font(tk.captionStrong).foregroundStyle(.secondary)
                    .accessibilityAddTraits(.isHeader)
                Text(ClockText.text(seconds: over ? 0 : left)).font(tk.clock).monospacedDigit()
                    .lineLimit(1).minimumScaleFactor(0.4)
                    .opacity(session.state == .paused ? 0.5 : 1)
                    .accessibilityLabel("Time left")
                    .accessibilityValue(ClockText.spoken(seconds: over ? 0 : left))
                    .accessibilityAddTraits(.updatesFrequently)
                Text(over ? "Done." : step?.focus ?? "").font(tk.body).multilineTextAlignment(.center)
                if let next, !over { NextRow(title: name(next), detail: ClockText.text(seconds: next.seconds), tokens: tk) }
                Spacer(minLength: 0)
                AccentButton(title: over ? "Done" : session.state == .paused ? "Resume" : "Pause", tokens: tk) {
                    over ? finish() : toggle()
                }
                PlainAction(title: "End", tokens: tk, action: finish)
            }
            .sensoryFeedback(.impact, trigger: step?.startSecond)
            .sensoryFeedback(.success, trigger: over)
            .onChange(of: step?.startSecond) { _, _ in SoundPlayer.shared.play(.change, activityID: plan.entry.id) }
            .onChange(of: over) { _, done in if done { SoundPlayer.shared.play(.finish, activityID: plan.entry.id) } }
        }
    }

    private func toggle() {
        if session?.state == .paused { session?.resume(at: Date()) } else { session?.pause(at: Date()) }
    }

    private func finish() {
        guard var s = session else { return dismiss() }
        let now = Date()
        s.finish(at: now)
        session = s
        heart = HeartRate.shared.finish() ?? heart
        if history.record(s, at: now, heart: heart) { summary = s.elapsed(at: now) } else { dismiss() }
    }

    private func name(_ step: BoxingStep) -> String {
        switch step.kind {
        case .warmUp: "Warm-up"
        case .coolDown: "Cool-down"
        case .rest: "Rest"
        case .work: "\(step.section?.title ?? "Round"), round \(step.round) of \(step.roundsInSection)"
        }
    }

    private func heading(_ step: BoxingStep?) -> String { step.map { name($0).uppercased() } ?? "" }
}
