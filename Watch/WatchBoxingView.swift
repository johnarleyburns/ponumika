import SwiftUI
import PonumikaCore

/// Boxing on the Watch: the amateur routine from the prototype defaults, round by round.
/// Round time, rest and routine are set on the iPhone's Boxing screen; the Watch keeps the
/// defaults. One green check ends the run. No buttons in the top bar.
struct WatchBoxingView: View {
    let plan: RunPlan
    let history: HistoryStore
    @State private var session: RunSession
    private let settings = BoxingSettings().clamped()
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(plan: RunPlan, history: HistoryStore) {
        self.plan = plan
        self.history = history
        let s = BoxingSettings().clamped()
        _session = State(initialValue: RunSession(activityID: plan.entry.id,
                                                  duration: .fixed(seconds: BoxingPlan.totalSeconds(s)),
                                                  startedAt: Date()))
    }

    var body: some View {
        withTokens { tk in
            let steps = BoxingPlan.steps(settings)
            TimelineView(.animation(minimumInterval: reduceMotion ? 1 : 1.0 / 15)) { ctx in
                let elapsed = session.elapsed(at: ctx.date)
                let step = BoxingPlan.step(at: elapsed, in: steps)
                let over = session.isComplete(at: ctx.date)
                let left = max(0, (step?.endSecond ?? 0) - elapsed)
                VStack(spacing: Space.s1) {
                    Text(heading(step)).font(tk.captionStrong).foregroundStyle(.secondary)
                    Text(ClockText.text(seconds: over ? 0 : left))
                        .font(tk.clock).monospacedDigit().lineLimit(1).minimumScaleFactor(0.5)
                        .accessibilityLabel("Time left")
                        .accessibilityValue(ClockText.spoken(seconds: over ? 0 : left))
                        .accessibilityAddTraits(.updatesFrequently)
                    SceneFigure(entry: plan.entry, seconds: reduceMotion ? 0 : session.elapsedExact(at: ctx.date), tokens: tk)
                        .frame(height: 56)
                    HeartRateLine(now: ctx.date, tokens: tk)
                    Text(over ? "Done" : step?.focus ?? "").font(tk.caption).lineLimit(2)
                        .multilineTextAlignment(.center)
                    Spacer(minLength: 0)
                }
                .sensoryFeedback(.impact, trigger: step?.startSecond)
                .sensoryFeedback(.success, trigger: over)
            }
            .safeAreaInset(edge: .bottom) {
                CheckButton(label: "Finish", tokens: tk, fullWidth: true) {
                    session.finish(at: Date())
                    history.record(session, at: Date(), heart: WatchWorkout.shared.heart)
                    dismiss()
                }
            }
            .navigationBarBackButtonHidden(true)
            .healthWorkout(plan.entry, paused: false) { session.isComplete(at: Date()) }
        }
    }

    private func heading(_ step: BoxingStep?) -> String {
        guard let step else { return "" }
        switch step.kind {
        case .warmUp: return "WARM-UP"
        case .coolDown: return "COOL-DOWN"
        case .rest: return "REST"
        case .work: return "ROUND \(step.overall) OF \(step.totalRounds)"
        }
    }
}
