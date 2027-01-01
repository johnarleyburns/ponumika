import SwiftUI
import PonumikaCore

/// The Watch run page: clock, figure, one tip, and a large green check pinned
/// to the bottom. Tap the clock to pause. There is no Back button: the check
/// already ends the run, and the top bar has nothing to press.
struct WatchRunView: View {
    let plan: RunPlan
    let history: HistoryStore
    @State private var session: RunSession
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(plan: RunPlan, history: HistoryStore) {
        self.plan = plan
        self.history = history
        _session = State(initialValue: plan.newSession(at: Date()))
    }

    var body: some View {
        withTokens { tk in
            TimelineView(.animation(minimumInterval: reduceMotion ? 1 : 1.0 / 15)) { ctx in
                let exact = session.elapsedExact(at: ctx.date)
                let elapsed = session.elapsed(at: ctx.date)
                let tip = plan.schedule.current(elapsed: elapsed)
                let over = session.isComplete(at: ctx.date)
                VStack(spacing: Space.s1) {
                    Button { toggle() } label: {
                        Text(ClockText.text(seconds: session.displaySeconds(at: ctx.date)))
                            .font(tk.clock).monospacedDigit()
                            .lineLimit(1).minimumScaleFactor(0.5)
                            .opacity(session.state == .paused ? 0.5 : 1)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(session.state == .paused ? "Paused. Tap to resume" : "Tap to pause")
                    .accessibilityValue(ClockText.spoken(seconds: session.displaySeconds(at: ctx.date)))
                    .accessibilityAddTraits(.updatesFrequently)
                    SceneFigure(entry: plan.entry, seconds: reduceMotion ? 0 : exact, tokens: tk)
                        .frame(height: 56)
                    HeartRateLine(now: ctx.date, tokens: tk)
                    Text(over ? "Done" : tip?.tip.text ?? "")
                        .font(tk.caption)
                        .lineLimit(3)
                        .multilineTextAlignment(.center)
                    if let tip, !over, tip.tip.needsSourceFlag {
                        CautionLine(text: "No source yet", tokens: tk)
                    }
                    Spacer(minLength: 0)
                }
                .sensoryFeedback(.impact, trigger: tip?.tip.text)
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
            .healthWorkout(plan.entry, paused: session.state == .paused) { session.isComplete(at: Date()) }
        }
    }

    private func toggle() {
        switch session.state {
        case .running: session.pause(at: Date())
        case .paused: session.resume(at: Date())
        case .finished: break
        }
    }
}
