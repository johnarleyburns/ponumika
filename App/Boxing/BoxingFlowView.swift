import SwiftUI
import PonumikaCore

/// Boxing: choose Amateur, Pro or Custom, set round and rest, then follow the
/// rounds. Round time and rest are always yours to change.
struct BoxingFlowView: View {
    let plan: RunPlan
    let history: HistoryStore
    @State private var settings = BoxingSettings()
    @State private var session: RunSession?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        withTokens { tk in
            Group {
                if let session {
                    run(session, tk)
                } else {
                    setup(tk)
                }
            }
            .padding(.horizontal, Space.s4)
            .padding(.vertical, Space.s4)
            .frame(maxWidth: tk.contentWidth)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(ActivityBackground(entry: plan.entry, tokens: tk))
        }
    }

    // MARK: Setup

    private func setup(_ tk: Tokens) -> some View {
        VStack(spacing: Space.s3) {
            Text("Boxing").font(tk.title).foregroundStyle(tk.onGradient)
            Picker("Routine", selection: $settings.kind) {
                ForEach(BoxingRoutineKind.allCases, id: \.self) { Text($0.title).tag($0) }
            }
            .pickerStyle(.segmented)
            Text("\(BoxingPlan.totalRounds(settings)) rounds · \(BoxingPlan.totalSeconds(settings) / 60) min · "
                 + settings.rounds.map(String.init).joined(separator: "/"))
                .font(tk.caption).foregroundStyle(tk.onGradientSecondary)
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
            PrimaryButton(title: "Start", tokens: tk, enabled: BoxingPlan.totalRounds(settings) > 0) {
                let s = settings.clamped()
                settings = s
                SoundPlayer.shared.play(.start, activityID: plan.entry.id)
                session = RunSession(activityID: plan.entry.id,
                                     duration: .fixed(seconds: BoxingPlan.totalSeconds(s)), startedAt: Date())
            }
            QuietButton(title: "Close", tokens: tk) { dismiss() }
        }
    }

    private func label(_ seconds: Int) -> String {
        seconds == 0 ? "Off" : seconds % 60 == 0 ? "\(seconds / 60) min" : seconds >= 60 ? "\(seconds / 60):" + String(format: "%02d", seconds % 60) : "\(seconds) s"
    }

    // MARK: Run

    private func run(_ session: RunSession, _ tk: Tokens) -> some View {
        let steps = BoxingPlan.steps(settings)
        return TimelineView(.animation(minimumInterval: reduceMotion ? 0.25 : 1.0 / 15)) { ctx in
            let elapsed = session.elapsed(at: ctx.date)
            let step = BoxingPlan.step(at: elapsed, in: steps)
            let over = session.isComplete(at: ctx.date)
            let left = max(0, (step?.endSecond ?? 0) - elapsed)
            VStack(spacing: Space.s4) {
                Text(heading(step)).font(tk.captionStrong).foregroundStyle(tk.onGradientSecondary)
                    .accessibilityAddTraits(.isHeader)
                Text(ClockText.text(seconds: over ? 0 : left)).font(tk.clock).monospacedDigit()
                    .lineLimit(1).minimumScaleFactor(0.4).foregroundStyle(tk.onGradient)
                    .accessibilityLabel("Time left")
                    .accessibilityValue(ClockText.spoken(seconds: over ? 0 : left))
                    .accessibilityAddTraits(.updatesFrequently)
                SceneFigure(entry: plan.entry, seconds: reduceMotion ? 0 : session.elapsedExact(at: ctx.date), tokens: tk)
                    .frame(maxWidth: .infinity, maxHeight: 180 * tk.scale)
                    .accessibilityHidden(true)
                if let step, step.kind == .work || step.kind == .rest {
                    Text("Round \(step.overall) of \(step.totalRounds)").font(tk.caption).foregroundStyle(tk.onGradientSecondary)
                }
                Text(over ? "Done. Nice work." : step?.focus ?? "").font(tk.body).foregroundStyle(tk.onGradient)
                    .multilineTextAlignment(.center)
                if let next = step?.next {
                    Text("Next: \(next)").font(tk.caption).foregroundStyle(tk.onGradientSecondary)
                }
                Spacer(minLength: 0)
                CheckButton(label: "Finish", tokens: tk) {
                    var s = session
                    s.finish(at: Date())
                    history.record(s, at: Date())
                    dismiss()
                }
            }
            .sensoryFeedback(.impact, trigger: step?.startSecond)
            .sensoryFeedback(.success, trigger: over)
            .onChange(of: step?.startSecond) { _, _ in SoundPlayer.shared.play(.change, activityID: plan.entry.id) }
            .onChange(of: over) { _, done in if done { SoundPlayer.shared.play(.finish, activityID: plan.entry.id) } }
        }
    }

    private func heading(_ step: BoxingStep?) -> String {
        guard let step else { return "" }
        switch step.kind {
        case .warmUp: return "WARM-UP"
        case .coolDown: return "COOL-DOWN"
        case .rest: return "REST"
        case .work: return "\(step.section?.title.uppercased() ?? "") · ROUND \(step.round) OF \(step.roundsInSection)"
        }
    }
}
