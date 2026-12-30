import SwiftUI
import PonumikaCore

/// The run screen, as in the web prototype: back and settings on top, the big
/// warm clock, a thin progress bar, the activity's scene card with its figure,
/// one line of guidance, one Pause button and a quiet End. Tap the clock to pause too.
struct RunView: View {
    let plan: RunPlan
    let history: HistoryStore
    @State private var session: RunSession
    @State private var showSettings = false
    @AppStorage("run.cartoon") private var cartoon = true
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
            .background(Color(.systemGroupedBackground).ignoresSafeArea())
        }
        .onAppear {
            setScreenStaysOn(true)
            SoundPlayer.shared.play(.start, activityID: plan.entry.id)
        }
        .onDisappear { setScreenStaysOn(false) }
        .sheet(isPresented: $showSettings) {
            RunSettingsSheet(entryName: plan.entry.name, cartoon: $cartoon)
                .presentationDetents([.medium])
        }
    }

    private func progress(now: Date) -> Double {
        guard case .fixed(let total) = plan.duration, total > 0 else { return 0 }
        return min(1, session.elapsedExact(at: now) / Double(total))
    }

    private func content(_ tk: Tokens, now: Date) -> some View {
        let exact = session.elapsedExact(at: now)
        let elapsed = session.elapsed(at: now)
        let tip = plan.schedule.current(elapsed: elapsed)
        let finished = session.state == .finished || session.isComplete(at: now)
        let paused = session.state == .paused

        return VStack(spacing: Space.s3) {
            HStack {
                Button { finish(at: Date()) } label: {
                    Image(systemName: "chevron.left").frame(minWidth: tk.tapTarget, minHeight: tk.tapTarget)
                }
                .accessibilityLabel("Back")
                Spacer()
                Text(plan.entry.name).font(tk.bodyStrong).accessibilityAddTraits(.isHeader)
                Spacer()
                Button { showSettings = true } label: {
                    Image(systemName: "gearshape").frame(minWidth: tk.tapTarget, minHeight: tk.tapTarget)
                }
                .accessibilityLabel("Activity settings")
            }
            .foregroundStyle(tk.accent)

            Button { toggle(at: Date()) } label: {
                Text(ClockText.text(seconds: session.displaySeconds(at: now)))
                    .font(tk.clock)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.4)
                    .foregroundStyle(tk.caution)
                    .opacity(paused ? 0.5 : 1)
                    .frame(minHeight: tk.tapTarget)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(paused ? "Paused. Tap to resume" : "Tap to pause")
            .accessibilityValue(ClockText.spoken(seconds: session.displaySeconds(at: now)))
            .accessibilityAddTraits(.updatesFrequently)

            ProgressView(value: progress(now: now))
                .tint(tk.accent)
                .accessibilityHidden(true)

            ActivityFigure(id: plan.entry.figureID, seconds: (reduceMotion || !cartoon) ? 0 : exact)
                .padding(Space.s3)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 200, maxHeight: 340)
                .background(tk.gradient(for: plan.entry),
                            in: RoundedRectangle(cornerRadius: tk.cardRadius, style: .continuous))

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

            Button { finished ? finish(at: Date()) : toggle(at: Date()) } label: {
                Text(finished ? "Done" : (paused ? "Resume" : "Pause"))
                    .font(tk.bodyStrong)
                    .frame(maxWidth: .infinity, minHeight: tk.ctaHeight)
            }
            .buttonStyle(.glassProminent)
            .tint(tk.accent)

            Button { finish(at: Date()) } label: {
                Text("End").font(tk.body).frame(minWidth: tk.tapTarget, minHeight: tk.tapTarget)
            }
            .buttonStyle(.plain)
            .foregroundStyle(.secondary)
            .padding(.bottom, Space.s2)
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
                Text("Done. Nice work.").font(tokens.bodyStrong)
            } else if let tip {
                Text(tip.tip.text)
                    .font(tokens.body)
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
                    .foregroundStyle(tokens.accent)
                    .underline()
                    .frame(minHeight: tokens.tapTarget)
            } else {
                Text("Source: \(source.title)")
                    .font(tokens.caption)
                    .foregroundStyle(.secondary)
            }
        } else {
            CautionLine(text: "No source yet: general guidance", tokens: tokens)
        }
    }
}

/// Settings that apply right now, as in the prototype's "Activity settings" sheet.
private struct RunSettingsSheet: View {
    let entryName: String
    @Binding var cartoon: Bool
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section { Toggle("Cartoon animation", isOn: $cartoon) } footer: {
                    Text("Changes apply right now. Pause first if you like.")
                }
            }
            .navigationTitle("\(entryName) settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
        }
    }
}
