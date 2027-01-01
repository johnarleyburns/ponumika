import SwiftUI
import PonumikaCore
import PonumikaYoga
import PonumikaYogaPhotos

/// Yoga: pick a routine, then hold each pose in turn. The check moves on early.
struct YogaFlowView: View {
    let plan: RunPlan
    let history: HistoryStore
    @State private var routineID: String?
    @State private var steps: [YogaStep] = []
    @State private var session: RunSession?
    @State private var skipped = 0
    @State private var photoPoseID: String?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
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
            .background(ActivityBackground(entry: plan.entry, tokens: tk))
        }
    }

    private func picker(_ tk: Tokens) -> some View {
        VStack(spacing: Space.s3) {
            Text("Yoga").font(tk.title).foregroundStyle(tk.onGradient)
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
                Text(YogaLibrary.credit).font(tk.caption).foregroundStyle(tk.onGradientSecondary)
            } else {
                Text("Yoga routines are unavailable.").font(tk.body).foregroundStyle(tk.onGradient)
            }
            QuietButton(title: "Close", tokens: tk) { dismiss() }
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
        TimelineView(.animation(minimumInterval: reduceMotion ? 0.25 : 1.0 / 15)) { ctx in
            // Skipping a pose moves the clock forward to the start of the next one.
            let elapsed = session.elapsed(at: ctx.date) + skipped
            let step = YogaLibrary.step(at: elapsed, in: steps)
            let over = elapsed >= YogaLibrary.totalSeconds(steps)
            let left = max(0, (step?.endSecond ?? 0) - elapsed)
            VStack(spacing: Space.s4) {
                Text(step?.section.uppercased() ?? "").font(tk.captionStrong).foregroundStyle(tk.onGradientSecondary)
                    .accessibilityAddTraits(.isHeader)
                // Pictures are optional: tap the pose name to see the photo.
                Button { if !over { photoPoseID = step?.pose.id } } label: {
                    Text(over ? "Done" : step?.pose.name ?? "").font(tk.title).foregroundStyle(tk.onGradient)
                        .multilineTextAlignment(.center)
                        .frame(minHeight: tk.tapTarget)
                }
                .buttonStyle(.plain)
                .accessibilityHint(over ? "" : "Shows the pose photo")
                if let sanskrit = step?.pose.sanskrit, !sanskrit.isEmpty, !over {
                    Text(sanskrit).font(tk.caption).foregroundStyle(tk.onGradientSecondary)
                }
                if let side = step?.side, side != "none", !over {
                    Text(side.capitalized + " side").font(tk.captionStrong).foregroundStyle(tk.onGradient)
                }
                Text(ClockText.text(seconds: over ? 0 : left)).font(tk.clock).monospacedDigit()
                    .lineLimit(1).minimumScaleFactor(0.4).foregroundStyle(tk.onGradient)
                    .accessibilityLabel("Time left")
                    .accessibilityValue(ClockText.spoken(seconds: over ? 0 : left))
                    .accessibilityAddTraits(.updatesFrequently)
                SceneFigure(entry: plan.entry, seconds: reduceMotion ? 0 : session.elapsedExact(at: ctx.date), tokens: tk)
                    .frame(maxWidth: .infinity, maxHeight: 180 * tk.scale)
                    .accessibilityHidden(true)
                Text(over ? "Nice work." : cue(step)).font(tk.body).foregroundStyle(tk.onGradient).multilineTextAlignment(.center)
                Spacer(minLength: 0)
                CheckButton(label: over ? "Finish" : "Next pose", tokens: tk) {
                    if over {
                        var s = session
                        s.finish(at: Date())
                        history.record(s, at: Date())
                        dismiss()
                    } else if let step {
                        skipped += max(0, step.endSecond - elapsed)
                    }
                }
            }
            .sheet(isPresented: Binding(get: { photoPoseID != nil }, set: { if !$0 { photoPoseID = nil } })) {
                if let id = photoPoseID { PosePhotoSheet(poseID: id, tk: tk) }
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

/// The pose photograph with the credit its licence requires.
private struct PosePhotoSheet: View {
    let poseID: String
    let tk: Tokens
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let photo = YogaPhoto.photo(forPoseId: poseID)
        ScrollView {
            VStack(spacing: Space.s3) {
                if let photo {
                    AsyncImage(url: photo.url) { image in
                        image.resizable().scaledToFit()
                    } placeholder: { ProgressView() }
                    .clipShape(RoundedRectangle(cornerRadius: tk.cardRadius, style: .continuous))
                    .accessibilityLabel(photo.altText)
                    if photo.isRepresentative {
                        Text("Shows the closest base pose.").font(tk.caption).foregroundStyle(.secondary)
                    }
                    Text(photo.attribution).font(tk.caption).foregroundStyle(.secondary)
                } else {
                    Text("No photo for this pose.").font(tk.body)
                }
                Button("Done") { dismiss() }.font(tk.bodyStrong)
                    .frame(minHeight: tk.tapTarget)
            }
            .padding(Space.s4)
        }
    }
}
