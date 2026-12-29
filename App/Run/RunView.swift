import SwiftUI
import PonumikaCore

/// The run screen: a big clock, the figure moving at the activity's beat, the
/// current tip with its source, and one green check to finish. Everything else
/// is hidden but reachable: tap the clock to pause or resume.
struct RunView: View {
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
            // Reduce Motion: the clock still ticks each second, the figure holds still.
            TimelineView(.animation(minimumInterval: reduceMotion ? 1.0 : 1.0 / 30)) { context in
                content(tk, now: context.date)
            }
            .background(ActivityBackground(entry: plan.entry, tokens: tk))
        }
        .onAppear {
            setScreenStaysOn(true)
            SoundPlayer.shared.play(.start, activityID: plan.entry.id)
        }
        .onDisappear { setScreenStaysOn(false) }
    }

    private func content(_ tk: Tokens, now: Date) -> some View {
        let exact = session.elapsedExact(at: now)
        let elapsed = session.elapsed(at: now)
        let tip = plan.schedule.current(elapsed: elapsed)
        let finished = session.state == .finished || session.isComplete(at: now)
        let paused = session.state == .paused

        return VStack(spacing: Space.s4) {
            Text(plan.entry.name)
                .font(tk.captionStrong)
                .foregroundStyle(tk.onGradientSecondary)
                .padding(.top, Space.s4)
                .accessibilityAddTraits(.isHeader)

            Button { toggle(at: Date()) } label: {
                Text(ClockText.text(seconds: session.displaySeconds(at: now)))
                    .font(tk.clock)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.4)
                    .foregroundStyle(tk.onGradient)
                    .opacity(paused ? 0.5 : 1)
                    .frame(minHeight: tk.tapTarget)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(paused ? "Paused. Tap to resume" : "Tap to pause")
            .accessibilityValue(ClockText.spoken(seconds: session.displaySeconds(at: now)))
            .accessibilityAddTraits(.updatesFrequently)

            StickFigureView(pose: FigureAnimation.pose(style: plan.entry.figure, bpm: plan.entry.bpm,
                                                       elapsed: reduceMotion ? 0 : exact))
                .frame(maxHeight: 260)

            TipCard(tip: tip, finished: finished, tokens: tk)
                .frame(minHeight: 96, alignment: .top)
                .sensoryFeedback(.impact, trigger: tip?.tip.text)
                .sensoryFeedback(.success, trigger: finished)
                .onChange(of: tip?.tip.text) { _, new in
                    if let new, !finished {
                        SoundPlayer.shared.play(.change, activityID: plan.entry.id)
                        AccessibilityNotification.Announcement(new).post()
                    }
                }
                .onChange(of: finished) { _, done in
                    if done { SoundPlayer.shared.play(.finish, activityID: plan.entry.id) }
                }

            Spacer(minLength: 0)

            CheckButton(label: finished ? "Done" : "Finish \(plan.entry.name)", tokens: tk) { finish(at: Date()) }
                .padding(.bottom, Space.s4)
        }
        .padding(.horizontal, Space.s4)
        .frame(maxWidth: tk.contentWidth)
        .frame(maxWidth: .infinity)
        .onChange(of: finished) { _, isFinished in
            if isFinished, session.state != .finished { session.finish(at: Date()) }
        }
    }

    private func toggle(at now: Date) {
        switch session.state {
        case .running: session.pause(at: now)
        case .paused: session.resume(at: now)
        case .finished: break
        }
    }

    /// The check ends the run, keeps it in history if it lasted a minute or
    /// more, and leaves.
    private func finish(at now: Date) {
        session.finish(at: now)
        history.record(session, at: now)
        dismiss()
    }

    private func setScreenStaysOn(_ on: Bool) {
        #if os(iOS)
        UIApplication.shared.isIdleTimerDisabled = on
        #endif
    }
}

/// One tip and where it comes from. A tip without a source says so, in warm
/// colour: tips are never presented as fact without one.
private struct TipCard: View {
    let tip: TimedTip?
    let finished: Bool
    let tokens: Tokens
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: Space.s2) {
            if finished {
                Text("Done. Nice work.")
                    .font(tokens.bodyStrong)
                    .foregroundStyle(tokens.onGradient)
            } else if let tip {
                Text(tip.tip.text)
                    .font(tokens.body)
                    .foregroundStyle(tokens.onGradient)
                    .multilineTextAlignment(.center)
                sourceLine(tip.tip)
            }
        }
        .animation(reduceMotion ? nil : .easeInOut(duration: Motion.duration), value: tip?.tip.text)
    }

    @ViewBuilder
    private func sourceLine(_ tip: Tip) -> some View {
        if let source = tip.source {
            if let url = source.url {
                Link("Source: \(source.title)", destination: url)
                    .font(tokens.caption)
                    .foregroundStyle(tokens.onGradientSecondary)
                    .underline()
                    .frame(minHeight: tokens.tapTarget)
            } else {
                Text("Source: \(source.title)")
                    .font(tokens.caption)
                    .foregroundStyle(tokens.onGradientSecondary)
            }
        } else {
            CautionLine(text: "No source yet: general guidance", tokens: tokens, onGradient: true)
        }
    }
}
