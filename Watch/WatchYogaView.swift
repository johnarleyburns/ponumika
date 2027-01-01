import SwiftUI
import PonumikaCore
import PonumikaYoga

/// Yoga on the Watch: pick a routine, then one pose at a time with its clock. The green
/// check moves to the next pose. Pose photos are on the iPhone only.
struct WatchYogaView: View {
    let plan: RunPlan
    let history: HistoryStore
    @State private var steps: [YogaStep] = []
    @State private var session: RunSession?
    @State private var skipped = 0
    @State private var kept: Bool?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private let library = try? YogaLibrary.bundled()

    var body: some View {
        withTokens { tk in
            Group {
                if let kept {
                    WatchSummary(name: "Yoga", seconds: session?.elapsed(at: Date()) ?? 0, kept: kept, tokens: tk,
                                 done: { dismiss() }) { EmptyView() }
                } else if let session {
                    run(session, tk)
                        .healthWorkout(plan.entry, paused: session.state == .paused) { session.isComplete(at: Date()) }
                } else {
                    picker(tk)
                }
            }
            .navigationBarBackButtonHidden(true)
        }
    }

    private func picker(_ tk: Tokens) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.s2) {
                Text("Yoga").font(tk.title).accessibilityAddTraits(.isHeader)
                if let library {
                    ForEach(library.routines) { r in
                        Button { begin(r, library) } label: {
                            VStack(alignment: .leading, spacing: 0) {
                                Text(r.title).font(tk.body)
                                Text("\(r.minutes) min").font(tk.caption).foregroundStyle(.secondary)
                            }
                            .padding(.horizontal, Space.s3)
                            .frame(maxWidth: .infinity, minHeight: tk.tapTarget, alignment: .leading)
                            .background(Color.secondary.opacity(0.2),
                                        in: RoundedRectangle(cornerRadius: tk.controlRadius, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                } else {
                    Text("Yoga routines are unavailable.").font(tk.caption)
                }
                Button("Back") { dismiss() }
                    .font(tk.body).frame(maxWidth: .infinity, minHeight: tk.tapTarget)
            }
            .padding(.horizontal, Space.s2)
        }
    }

    private func begin(_ r: YogaRoutine, _ library: YogaLibrary) {
        let s = library.steps(forRoutine: r.id)
        guard !s.isEmpty else { return }
        steps = s
        session = RunSession(activityID: plan.entry.id, duration: .fixed(seconds: YogaLibrary.totalSeconds(s)),
                             startedAt: Date())
    }

    private func run(_ session: RunSession, _ tk: Tokens) -> some View {
        let total = max(1, YogaLibrary.totalSeconds(steps))
        return TimelineView(.animation(minimumInterval: reduceMotion ? 1 : 1.0 / 10)) { ctx in
            let elapsed = session.elapsed(at: ctx.date) + skipped
            let step = YogaLibrary.step(at: elapsed, in: steps)
            let over = elapsed >= total
            let left = max(0, (step?.endSecond ?? 0) - elapsed)
            let number = step.flatMap { s in steps.firstIndex { $0.startSecond == s.startSecond } }.map { $0 + 1 } ?? steps.count
            WatchRunPages(name: "Yoga", paused: session.state == .paused, tokens: tk,
                          toggle: toggle, save: finish, discard: discard) {
                VStack(spacing: Space.s1) {
                    Text(session.state == .paused ? "Paused" : "Pose \(number) of \(steps.count)")
                        .font(tk.caption).foregroundStyle(.secondary)
                    Text(step?.pose.name ?? "").font(tk.bodyStrong).lineLimit(3).minimumScaleFactor(0.8)
                        .multilineTextAlignment(.center)
                    if let side = step?.side, side != "none" {
                        Text(side.capitalized + " side").font(tk.caption).foregroundStyle(.secondary)
                    }
                    CountdownRing(left: left, total: step?.holdSeconds ?? 1, color: tk.accent, tokens: tk, size: 62)
                    Spacer(minLength: 0)
                }
                .safeAreaInset(edge: .bottom) {
                    CheckButton(label: "Next pose", tokens: tk, fullWidth: true) {
                        if let step { skipped += max(0, step.endSecond - elapsed) }
                    }
                }
            } extra: {
                WatchMetrics(entry: plan.entry, label: "Yoga", clock: ClockText.text(seconds: elapsed),
                             spoken: ClockText.spoken(seconds: elapsed), progress: Double(elapsed) / Double(total),
                             line: "\(ClockText.text(seconds: max(0, total - elapsed))) left",
                             seconds: session.elapsedExact(at: ctx.date), paused: session.state == .paused,
                             now: ctx.date, tokens: tk)
                    .tag(2)
            }
            .sensoryFeedback(.impact, trigger: step?.startSecond)
            .onChange(of: over) { _, done in if done { finish() } }
        }
    }

    private func toggle() {
        if session?.state == .paused { session?.resume(at: Date()) } else { session?.pause(at: Date()) }
    }

    private func finish() {
        guard kept == nil, var s = session else { return }
        let now = Date()
        s.finish(at: now)
        session = s
        history.record(s, at: now, heart: WatchWorkout.shared.heart)
        let long = s.elapsed(at: now) >= RunRecord.minimumSeconds
        WatchWorkout.shared.finish(save: long)
        kept = long
    }

    private func discard() {
        WatchWorkout.shared.finish(save: false)
        dismiss()
    }
}
