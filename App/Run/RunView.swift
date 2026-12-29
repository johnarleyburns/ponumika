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

    init(plan: RunPlan, history: HistoryStore) {
        self.plan = plan
        self.history = history
        _session = State(initialValue: plan.newSession(at: Date()))
    }

    var body: some View {
        withTokens { tk in
            TimelineView(.animation(minimumInterval: 1.0 / 30)) { context in
                content(tk, now: context.date)
            }
            .background(
                LinearGradient(colors: [Color(hex: plan.entry.gradient.top), Color(hex: plan.entry.gradient.bottom)],
                               startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea())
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
                .foregroundStyle(.white.opacity(0.8))
                .padding(.top, Space.s4)

            Button { toggle(at: Date()) } label: {
                Text(ClockText.text(seconds: session.displaySeconds(at: now)))
                    .font(tk.clock)
                    .monospacedDigit()
                    .foregroundStyle(.white)
                    .opacity(paused ? 0.5 : 1)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(paused ? "Paused. Tap to resume" : "Tap to pause")

            StickFigureView(pose: FigureAnimation.pose(style: plan.entry.figure, bpm: plan.entry.bpm, elapsed: exact))
                .frame(maxHeight: 260)

            TipCard(tip: tip, finished: finished, tokens: tk)
                .frame(minHeight: 96, alignment: .top)
                .sensoryFeedback(.impact, trigger: tip?.tip.text)
                .sensoryFeedback(.success, trigger: finished)
                .onChange(of: tip?.tip.text) { _, new in
                    if new != nil, !finished { SoundPlayer.shared.play(.change, activityID: plan.entry.id) }
                }
                .onChange(of: finished) { _, done in
                    if done { SoundPlayer.shared.play(.finish, activityID: plan.entry.id) }
                }

            Spacer(minLength: 0)

            Button { finish(at: Date()) } label: {
                Image(systemName: "checkmark")
                    .font(tk.title)
                    .foregroundStyle(.white)
                    .frame(width: tk.ctaHeight * 1.4, height: tk.ctaHeight)
                    .background(Color.green, in: Capsule())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(finished ? "Done" : "Finish \(plan.entry.name)")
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

    var body: some View {
        VStack(spacing: Space.s2) {
            if finished {
                Text("Done. Nice work.")
                    .font(tokens.bodyStrong)
                    .foregroundStyle(.white)
            } else if let tip {
                Text(tip.tip.text)
                    .font(tokens.body)
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                sourceLine(tip.tip)
            }
        }
        .animation(.easeInOut(duration: Motion.duration), value: tip?.tip.text)
    }

    @ViewBuilder
    private func sourceLine(_ tip: Tip) -> some View {
        if let source = tip.source {
            if let url = source.url {
                Link("Source: \(source.title)", destination: url)
                    .font(tokens.caption)
                    .foregroundStyle(.white.opacity(0.75))
            } else {
                Text("Source: \(source.title)")
                    .font(tokens.caption)
                    .foregroundStyle(.white.opacity(0.75))
            }
        } else {
            Text("⚠ No source yet: general guidance")
                .font(tokens.caption)
                .foregroundStyle(Color.orange)
        }
    }
}
