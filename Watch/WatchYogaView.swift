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
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private let library = try? YogaLibrary.bundled()

    var body: some View {
        withTokens { tk in
            Group {
                if let session {
                    run(session, tk)
                        .healthWorkout(plan.entry, paused: false) { session.isComplete(at: Date()) }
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
                            .frame(maxWidth: .infinity, minHeight: tk.tapTarget, alignment: .leading)
                        }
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
        TimelineView(.animation(minimumInterval: reduceMotion ? 1 : 1.0 / 15)) { ctx in
            let elapsed = session.elapsed(at: ctx.date) + skipped
            let step = YogaLibrary.step(at: elapsed, in: steps)
            let over = elapsed >= YogaLibrary.totalSeconds(steps)
            let left = max(0, (step?.endSecond ?? 0) - elapsed)
            VStack(spacing: Space.s1) {
                Text(over ? "Done" : step?.pose.name ?? "").font(tk.bodyStrong).lineLimit(2)
                    .multilineTextAlignment(.center)
                if let side = step?.side, side != "none", !over {
                    Text(side.capitalized + " side").font(tk.caption).foregroundStyle(.secondary)
                }
                Text(ClockText.text(seconds: over ? 0 : left))
                    .font(tk.clock).monospacedDigit().lineLimit(1).minimumScaleFactor(0.5)
                    .accessibilityLabel("Time left")
                    .accessibilityValue(ClockText.spoken(seconds: over ? 0 : left))
                    .accessibilityAddTraits(.updatesFrequently)
                HeartRateLine(now: ctx.date, tokens: tk)
                SceneFigure(entry: plan.entry, seconds: reduceMotion ? 0 : session.elapsedExact(at: ctx.date), tokens: tk)
                    .frame(height: 56)
                Spacer(minLength: 0)
            }
            .sensoryFeedback(.impact, trigger: step?.startSecond)
            .sensoryFeedback(.success, trigger: over)
            .safeAreaInset(edge: .bottom) {
                CheckButton(label: over ? "Finish" : "Next pose", tokens: tk, fullWidth: true) {
                    if over {
                        var s = session
                        s.finish(at: Date())
                        history.record(s, at: Date(), heart: WatchWorkout.shared.heart)
                        dismiss()
                    } else if let step {
                        skipped += max(0, step.endSecond - elapsed)
                    }
                }
            }
        }
    }
}
