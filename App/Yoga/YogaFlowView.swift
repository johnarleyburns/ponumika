import SwiftUI
import PonumikaCore
import PonumikaYoga

/// Yoga: pick a routine, then hold each pose in turn. The check moves on early.
struct YogaFlowView: View {
    let plan: RunPlan
    let history: HistoryStore
    @State private var routineID: String?
    @State private var steps: [YogaStep] = []
    @State private var session: RunSession?
    @State private var skipped = 0
    @Environment(\.dismiss) private var dismiss
    private let library = try? YogaLibrary.bundled()

    var body: some View {
        withTokens { tk in
            Group {
                if let session { run(session, tk) } else { picker(tk) }
            }
            .padding(.horizontal, Space.s4)
            .padding(.vertical, Space.s4)
            .frame(maxWidth: tk.contentWidth)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(
                LinearGradient(colors: [Color(hex: plan.entry.gradient.top), Color(hex: plan.entry.gradient.bottom)],
                               startPoint: .top, endPoint: .bottom).ignoresSafeArea())
        }
    }

    private func picker(_ tk: Tokens) -> some View {
        VStack(spacing: Space.s3) {
            Text("Yoga").font(tk.title).foregroundStyle(.white)
            if let library {
                List(library.routines) { r in
                    Button { begin(r, library) } label: {
                        VStack(alignment: .leading, spacing: Space.s1) {
                            Text(r.title).font(tk.bodyStrong)
                            Text("\(r.minutes) min · \(r.level)").font(tk.caption).foregroundStyle(.secondary)
                        }
                    }
                }
                .listStyle(.insetGrouped)
                .scrollContentBackground(.hidden)
                Text(YogaLibrary.credit).font(tk.caption).foregroundStyle(.white.opacity(0.7))
            } else {
                Text("Yoga routines are unavailable.").font(tk.body).foregroundStyle(.white)
            }
            Button("Close") { dismiss() }.font(tk.caption).foregroundStyle(.white.opacity(0.8))
        }
    }

    private func begin(_ r: YogaRoutine, _ library: YogaLibrary) {
        let s = library.steps(forRoutine: r.id)
        guard !s.isEmpty else { return }
        steps = s
        SoundPlayer.shared.play(.start, activityID: plan.entry.id)
        session = RunSession(activityID: plan.entry.id, duration: .fixed(seconds: YogaLibrary.totalSeconds(s)),
                             startedAt: Date())
    }

    private func run(_ session: RunSession, _ tk: Tokens) -> some View {
        TimelineView(.periodic(from: .now, by: 0.25)) { ctx in
            // Skipping a pose moves the clock forward to the start of the next one.
            let elapsed = session.elapsed(at: ctx.date) + skipped
            let step = YogaLibrary.step(at: elapsed, in: steps)
            let over = elapsed >= YogaLibrary.totalSeconds(steps)
            let left = max(0, (step?.endSecond ?? 0) - elapsed)
            VStack(spacing: Space.s4) {
                Text(step?.section.uppercased() ?? "").font(tk.captionStrong).foregroundStyle(.white.opacity(0.85))
                Text(over ? "Done" : step?.pose.name ?? "").font(tk.title).foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                if let sanskrit = step?.pose.sanskrit, !sanskrit.isEmpty, !over {
                    Text(sanskrit).font(tk.caption).foregroundStyle(.white.opacity(0.8))
                }
                if let side = step?.side, side != "none", !over {
                    Text(side.capitalized + " side").font(tk.captionStrong).foregroundStyle(.white)
                }
                Text(ClockText.text(seconds: over ? 0 : left)).font(tk.clock).monospacedDigit().foregroundStyle(.white)
                Text(over ? "Nice work." : cue(step)).font(tk.body).foregroundStyle(.white).multilineTextAlignment(.center)
                Spacer(minLength: 0)
                Button {
                    if over {
                        var s = session
                        s.finish(at: Date())
                        history.record(s, at: Date())
                        dismiss()
                    } else if let step {
                        skipped += max(0, step.endSecond - elapsed)
                    }
                } label: {
                    Image(systemName: "checkmark").font(tk.title).foregroundStyle(.white)
                        .frame(width: tk.ctaHeight * 1.4, height: tk.ctaHeight)
                        .background(Color.green, in: Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(over ? "Finish" : "Next pose")
            }
            .sensoryFeedback(.impact, trigger: step?.startSecond)
            .onChange(of: step?.startSecond) { _, _ in SoundPlayer.shared.play(.change, activityID: plan.entry.id) }
            .onChange(of: over) { _, done in if done { SoundPlayer.shared.play(.finish, activityID: plan.entry.id) } }
        }
    }

    private func cue(_ step: YogaStep?) -> String {
        guard let step else { return "" }
        if !step.cue.isEmpty { return step.cue }
        return step.pose.breathCue.isEmpty ? (step.pose.alignmentCues.first ?? "") : step.pose.breathCue
    }
}
