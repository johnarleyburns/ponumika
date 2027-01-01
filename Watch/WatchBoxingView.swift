import PonumikaCore
import SwiftUI

/// Boxing on the Watch: the amateur routine from the prototype defaults, round by round.
/// The big clock is the round; what to do is one swipe away and flashes as it changes.
struct WatchBoxingView: View {
    let plan: RunPlan
    let history: HistoryStore
    @State private var session: RunSession
    @State private var flash = TipFlash()
    @State private var kept: Bool?
    private let settings = BoxingSettings().clamped()
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(plan: RunPlan, history: HistoryStore) {
        self.plan = plan
        self.history = history
        _session = State(initialValue: RunSession(activityID: plan.entry.id,
                                                  duration: .fixed(seconds: BoxingPlan.totalSeconds(BoxingSettings().clamped())),
                                                  startedAt: Date()))
    }

    var body: some View {
        withTokens { tk in
            if let kept {
                WatchSummary(name: plan.entry.name, seconds: session.elapsed(at: Date()), kept: kept, tokens: tk,
                             done: { dismiss() }) { EmptyView() }
            } else {
                let steps = BoxingPlan.steps(settings)
                let total = BoxingPlan.totalSeconds(settings)
                TimelineView(.animation(minimumInterval: reduceMotion ? 1 : 1.0 / 10)) { ctx in
                    let elapsed = session.elapsed(at: ctx.date)
                    let step = BoxingPlan.step(at: elapsed, in: steps)
                    let left = max(0, (step?.endSecond ?? 0) - elapsed)
                    let over = session.isComplete(at: ctx.date)
                    WatchRunPages(name: plan.entry.name, paused: session.state == .paused, tokens: tk,
                                  toggle: toggle, save: finish, discard: discard) {
                        WatchMetrics(entry: plan.entry, label: heading(step), clock: ClockText.text(seconds: left),
                                     spoken: ClockText.spoken(seconds: left), progress: Double(elapsed) / Double(max(1, total)),
                                     line: "\(ClockText.text(seconds: max(0, total - elapsed))) left in all",
                                     seconds: session.elapsedExact(at: ctx.date), paused: session.state == .paused,
                                     now: ctx.date, tokens: tk, tip: flash.visible(at: ctx.date))
                    } extra: {
                        ScrollView {
                            VStack(alignment: .leading, spacing: Space.s2) {
                                Text(heading(step)).font(tk.captionStrong).foregroundStyle(tk.accent)
                                Text(step?.focus ?? "").font(tk.body)
                            }
                            .padding(.horizontal, Space.s2)
                        }
                        .tag(2)
                    }
                    .sensoryFeedback(.impact, trigger: step?.startSecond)
                    .onChange(of: step?.startSecond, initial: true) { _, _ in flash.show(step?.focus, at: Date()) }
                    .onChange(of: over) { _, done in if done { finish() } }
                }
                .healthWorkout(plan.entry, paused: session.state == .paused) { session.isComplete(at: Date()) }
            }
        }
        .navigationBarBackButtonHidden(true)
        .sensoryFeedback(.success, trigger: kept)
    }

    private func toggle() {
        if session.state == .paused { session.resume(at: Date()) } else { session.pause(at: Date()) }
    }

    private func finish() {
        guard kept == nil else { return }
        let now = Date()
        session.finish(at: now)
        history.record(session, at: now, heart: WatchWorkout.shared.heart)
        let long = session.elapsed(at: now) >= RunRecord.minimumSeconds
        WatchWorkout.shared.finish(save: long)
        kept = long
    }

    private func discard() {
        session.finish(at: Date())
        WatchWorkout.shared.finish(save: false)
        dismiss()
    }

    private func heading(_ step: BoxingStep?) -> String {
        guard let step else { return "" }
        switch step.kind {
        case .warmUp: return "Warm-up"
        case .coolDown: return "Cool-down"
        case .rest: return "Rest"
        case .work: return "Round \(step.overall) of \(step.totalRounds)"
        }
    }
}
