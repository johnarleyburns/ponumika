import SwiftUI
import PonumikaCore
import PonumikaYoga
import PonumikaYogaPhotos

/// Which routine a tap on Start begins: the one you chose, or the closest in length.
enum YogaPick {
    static let library = try? YogaLibrary.bundled()
    static let key = "yoga.routine"

    static func routine(minutes: Int) -> YogaRoutine? {
        guard let library else { return nil }
        if let id = UserDefaults.standard.string(forKey: key), let r = library.routines.first(where: { $0.id == id }) { return r }
        return library.routines.min { abs($0.minutes - minutes) < abs($1.minutes - minutes) }
    }
}

/// Yoga, as in the prototype: starts at once. Figure, pose, clock, one line, the next
/// pose, Pause, Next pose and End. Tap the pose name for its photo. The list of routines
/// is behind "More options".
struct YogaFlowView: View {
    let plan: RunPlan
    let history: HistoryStore
    @State private var steps: [YogaStep] = []
    @State private var session: RunSession?
    @State private var skipped = 0
    @State private var photoPoseID: String?
    @State private var summary: Int?
    @State private var heart: HeartSummary?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private let library = YogaPick.library

    init(plan: RunPlan, history: HistoryStore, skipSetup: Bool = false) {
        self.plan = plan
        self.history = history
        var minutes = 15
        if case .fixed(let seconds) = plan.duration { minutes = seconds / 60 }
        if skipSetup, let library = YogaPick.library, let r = YogaPick.routine(minutes: minutes) {
            let s = library.steps(forRoutine: r.id)
            if !s.isEmpty {
                _steps = State(initialValue: s)
                _session = State(initialValue: Self.newSession(plan.entry.id, s))
            }
        }
    }

    private static func newSession(_ id: String, _ s: [YogaStep]) -> RunSession {
        RunSession(activityID: id, duration: .fixed(seconds: YogaLibrary.totalSeconds(s)), startedAt: Date())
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
                    picker(tk)
                }
            }
            .runPage(tk)
        }
    }

    private func picker(_ tk: Tokens) -> some View {
        VStack(spacing: Space.s3) {
            Text("Yoga").font(tk.title).padding(.top, Space.s4)
            if let library {
                List(library.routines) { r in
                    Button { begin(r, library) } label: {
                        VStack(alignment: .leading, spacing: Space.s1) {
                            Text(r.title).font(tk.bodyStrong)
                            Text("\(r.minutes) min · \(r.level)").font(tk.caption).foregroundStyle(.secondary)
                        }
                    }
                    .foregroundStyle(.primary)
                }
                .listStyle(.insetGrouped)
                .scrollContentBackground(.hidden)
            } else {
                Text("Yoga routines are unavailable.").font(tk.body)
            }
            PlainAction(title: "Close", tokens: tk) { dismiss() }
        }
    }

    private func begin(_ r: YogaRoutine, _ library: YogaLibrary) {
        let s = library.steps(forRoutine: r.id)
        guard !s.isEmpty else { return }
        steps = s
        session = Self.newSession(plan.entry.id, s)
    }

    private func run(_ session: RunSession, _ tk: Tokens) -> some View {
        let total = max(1, YogaLibrary.totalSeconds(steps))
        return TimelineView(.animation(minimumInterval: reduceMotion ? 0.25 : 1.0 / 15)) { ctx in
            // Skipping a pose moves the clock forward to the start of the next one.
            let elapsed = session.elapsed(at: ctx.date) + skipped
            let step = YogaLibrary.step(at: elapsed, in: steps)
            let over = elapsed >= total
            let left = max(0, (step?.endSecond ?? 0) - elapsed)
            let next = step.flatMap { s in steps.first { $0.startSecond >= s.endSecond } }
            VStack(spacing: Space.s3) {
                RunTopBar(progress: Double(elapsed) / Double(total), tokens: tk, back: finish) {
                    Text(ClockText.text(seconds: max(0, total - elapsed))).accessibilityLabel("Time left in all")
                }
                SceneCard(entry: plan.entry, seconds: session.elapsedExact(at: ctx.date), tokens: tk)
                HeartLine(now: ctx.date, tokens: tk)
                // Pictures are optional: tap the pose name to see the photo.
                Button { if !over { photoPoseID = step?.pose.id } } label: {
                    Text(over ? "Done" : step?.pose.name ?? "").font(tk.title)
                        .multilineTextAlignment(.center)
                        .lineLimit(2).minimumScaleFactor(0.7)
                        .frame(minHeight: tk.tapTarget)
                }
                .buttonStyle(.plain)
                .accessibilityHint(over ? "" : "Shows the pose photo")
                Text(ClockText.text(seconds: over ? 0 : left)).font(tk.clock).monospacedDigit()
                    .lineLimit(1).minimumScaleFactor(0.4)
                    .opacity(session.state == .paused ? 0.5 : 1)
                    .accessibilityLabel("Time left")
                    .accessibilityValue(ClockText.spoken(seconds: over ? 0 : left))
                    .accessibilityAddTraits(.updatesFrequently)
                if let side = step?.side, side != "none", !over {
                    Text(side.capitalized + " side").font(tk.captionStrong).foregroundStyle(.secondary)
                }
                Text(over ? "" : cue(step)).font(tk.body).multilineTextAlignment(.center).lineLimit(3)
                if let next, !over { NextRow(title: next.pose.name, detail: "\(next.holdSeconds) s", tokens: tk) }
                Spacer(minLength: 0)
                AccentButton(title: over ? "Done" : session.state == .paused ? "Resume" : "Pause", tokens: tk) {
                    over ? finish() : toggle()
                }
                HStack {
                    if let step, !over {
                        PlainAction(title: "Next pose", tokens: tk) { skipped += max(0, step.endSecond - elapsed) }
                    }
                    PlainAction(title: "End", tokens: tk, action: finish)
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
