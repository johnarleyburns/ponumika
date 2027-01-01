import PonumikaCore
import SwiftUI

/// A run with the plain timer: the run page, the controls and the coach.
struct WatchRunView: View {
    let plan: RunPlan
    let history: HistoryStore
    @State private var session: RunSession
    @State private var flash = TipFlash()
    /// Set at the end: whether it was long enough to keep.
    @State private var kept: Bool?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(plan: RunPlan, history: HistoryStore) {
        self.plan = plan
        self.history = history
        _session = State(initialValue: plan.newSession(at: Date()))
    }

    var body: some View {
        withTokens { tk in
            if let kept {
                WatchSummary(name: plan.entry.name, seconds: session.elapsed(at: Date()), kept: kept, tokens: tk,
                             done: { dismiss() }) { EmptyView() }
            } else {
                TimelineView(.animation(minimumInterval: reduceMotion ? 1 : 1.0 / 10)) { ctx in
                    let elapsed = session.elapsed(at: ctx.date)
                    let tip = plan.schedule.current(elapsed: elapsed)
                    let over = session.isComplete(at: ctx.date)
                    WatchRunPages(name: plan.entry.name, paused: session.state == .paused, tokens: tk,
                                  toggle: toggle, save: finish, discard: discard) {
                        WatchMetrics(entry: plan.entry, label: plan.entry.name, clock: ClockText.text(seconds: elapsed),
                                     spoken: ClockText.spoken(seconds: elapsed), progress: progress(elapsed),
                                     line: remaining(elapsed), seconds: session.elapsedExact(at: ctx.date),
                                     paused: session.state == .paused, now: ctx.date, tokens: tk,
                                     tip: flash.visible(at: ctx.date))
                    } extra: {
                        WatchCoachPage(tip: tip, tokens: tk).tag(2)
                    }
                    .sensoryFeedback(.impact, trigger: tip?.tip.text)
                    .onChange(of: tip?.tip.text, initial: true) { _, new in flash.show(new, at: Date()) }
                    .onChange(of: over) { _, done in if done { finish() } }
                }
                .healthWorkout(plan.entry, paused: session.state == .paused) { session.isComplete(at: Date()) }
            }
        }
        .navigationBarBackButtonHidden(true)
        .sensoryFeedback(.success, trigger: kept)
    }

    private func progress(_ elapsed: Int) -> Double? {
        guard case .fixed(let total) = plan.duration, total > 0 else { return nil }
        return Double(elapsed) / Double(total)
    }

    private func remaining(_ elapsed: Int) -> String {
        guard case .fixed(let total) = plan.duration else { return "Until you end it" }
        return "\(ClockText.text(seconds: max(0, total - elapsed))) left"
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
}
