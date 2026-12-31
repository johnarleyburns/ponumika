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
    @AppStorage("run.voice") private var voice = true
    @AppStorage("run.music") private var music = false
    @AppStorage("music.style") private var musicStyle = "auto"
    @AppStorage("coach.style") private var styleRaw = CoachingStyle.full.rawValue
    @AppStorage("med.guided") private var medGuided = true
    @AppStorage("med.interval") private var medInterval = 0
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
            if speaks, let first = guidance.schedule.current(elapsed: 0) { Speaker.shared.say(first.tip.text) }
            if music, plan.entry.mode != .voice {
                MusicPlayer.shared.volume = speaks ? 0.5 : 1
                Task { await MusicPlayer.shared.start(style: MusicStyle(rawValue: musicStyle)
                                                       ?? MusicStyle.defaultStyle(for: plan.entry.id)) }
            }
        }
        .onDisappear {
            setScreenStaysOn(false)
            Speaker.shared.stop()
            MusicPlayer.shared.stop()
        }
        .sheet(isPresented: $showSettings) {
            RunSettingsSheet(entry: plan.entry)
                .presentationDetents([.medium])
        }
    }

    /// Tips after the coaching style, plus meditation's prompts and bells. Read live, so a change in
    /// the settings sheet applies right now.
    private var guidance: RunGuidance {
        RunGuidance(plan: plan, style: CoachingStyle(rawValue: styleRaw) ?? .full,
                    meditation: MeditationSettings(guided: medGuided, intervalMinutes: medInterval))
    }

    /// Driving is voice only: it always speaks.
    private var speaks: Bool { voice || plan.entry.mode == .voice }

    private func progress(now: Date) -> Double {
        guard case .fixed(let total) = plan.duration, total > 0 else { return 0 }
        return min(1, session.elapsedExact(at: now) / Double(total))
    }

    private func content(_ tk: Tokens, now: Date) -> some View {
        let exact = session.elapsedExact(at: now)
        let elapsed = session.elapsed(at: now)
        let g = guidance
        let tip = g.schedule.current(elapsed: elapsed)
        let rung = g.bellsRung(by: elapsed)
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

            if plan.entry.mode == .voice {
                Text("Voice guidance is on. Eyes on the road.")
                    .font(tk.body).multilineTextAlignment(.center)
                    .padding(Space.s4)
                    .frame(maxWidth: .infinity, minHeight: 200)
                    .background(tk.gradient(for: plan.entry).opacity(0.25),
                                in: RoundedRectangle(cornerRadius: tk.cardRadius, style: .continuous))
            } else {
                ActivityFigure(id: plan.entry.figureID, seconds: (reduceMotion || !cartoon) ? 0 : exact)
                    .padding(Space.s3)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 200, maxHeight: 340)
                    .background(tk.gradient(for: plan.entry),
                                in: RoundedRectangle(cornerRadius: tk.cardRadius, style: .continuous))
                    .overlay(alignment: .topTrailing) {
                        HStack(spacing: Space.s2) {
                            Button { voice.toggle() } label: {
                                Image(systemName: voice ? "speaker.wave.2.fill" : "speaker.slash.fill")
                                    .frame(minWidth: tk.tapTarget, minHeight: tk.tapTarget)
                            }
                            .accessibilityLabel("Voice guidance")
                            .accessibilityValue(voice ? "On" : "Off")
                            Button { cartoon.toggle() } label: {
                                Image(systemName: cartoon ? "figure.run" : "figure.stand")
                                    .frame(minWidth: tk.tapTarget, minHeight: tk.tapTarget)
                            }
                            .accessibilityLabel("Cartoon animation")
                            .accessibilityValue(cartoon ? "On" : "Off")
                        }
                        .buttonStyle(.glass)
                        .foregroundStyle(tk.onGradient)
                        .padding(Space.s2)
                    }
            }

            TipCard(tip: tip, finished: finished, tokens: tk)
                .frame(minHeight: 96, alignment: .top)
                .sensoryFeedback(.impact, trigger: tip?.tip.text)
                .sensoryFeedback(.success, trigger: finished)
                .onChange(of: tip?.tip.text) { _, new in
                    if let new, !finished {
                        SoundPlayer.shared.play(.change, activityID: plan.entry.id)
                        AccessibilityNotification.Announcement(new).post()
                        if speaks { Speaker.shared.say(new) }
                    }
                }
                .onChange(of: finished) { _, done in
                    if done { SoundPlayer.shared.play(.finish, activityID: plan.entry.id) }
                }

            if music, plan.entry.mode != .voice { MiniPlayer(player: MusicPlayer.shared, tokens: tk) }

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
        .onChange(of: rung) { old, new in
            // Meditation's interval and closing bells; the first bell is the start sound.
            if new > old, !finished { SoundPlayer.shared.play(.start, activityID: plan.entry.id) }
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

/// The music credit with play/pause and next. Shows what is playing and its licence.
private struct MiniPlayer: View {
    let player: MusicPlayer
    let tokens: Tokens

    var body: some View {
        HStack(spacing: Space.s2) {
            if let track = player.track {
                VStack(alignment: .leading, spacing: 0) {
                    Text(track.title).font(tokens.body).lineLimit(1)
                    Link(destination: track.pageURL) {
                        Text("\(track.creator.isEmpty ? "" : track.creator + ", ")\(ArchiveMusic.licenseName(track.licenseURL)), archive.org")
                            .font(tokens.caption).foregroundStyle(tokens.accent).underline().lineLimit(1)
                    }
                }
                Spacer(minLength: 0)
                Button { player.toggle() } label: {
                    Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                        .frame(minWidth: tokens.tapTarget, minHeight: tokens.tapTarget)
                }
                .accessibilityLabel(player.isPlaying ? "Pause music" : "Play music")
                Button { Task { await player.next() } } label: {
                    Image(systemName: "forward.fill").frame(minWidth: tokens.tapTarget, minHeight: tokens.tapTarget)
                }
                .accessibilityLabel("Next track")
            } else if let message = player.message {
                CautionLine(text: message, tokens: tokens)
            } else {
                Text("Finding music…").font(tokens.caption).foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, Space.s3)
        .frame(maxWidth: .infinity, minHeight: tokens.tapTarget, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground),
                    in: RoundedRectangle(cornerRadius: tokens.controlRadius, style: .continuous))
    }
}

/// Settings that apply right now, as in the prototype's "Activity settings" sheet.
private struct RunSettingsSheet: View {
    let entry: CatalogEntry
    @AppStorage("run.cartoon") private var cartoon = true
    @AppStorage("run.voice") private var voice = true
    @AppStorage("run.music") private var music = false
    @AppStorage("music.style") private var musicStyle = "auto"
    @AppStorage("coach.style") private var styleRaw = CoachingStyle.full.rawValue
    @AppStorage("coach.speed") private var speed = 0.95
    @AppStorage("med.guided") private var medGuided = true
    @AppStorage("med.interval") private var medInterval = 0
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                if entry.id == "med" {
                    Section("Meditation") {
                        Picker("Guidance", selection: $medGuided) {
                            Text("Guided").tag(true)
                            Text("Silent").tag(false)
                        }
                        Picker("Interval bell", selection: $medInterval) {
                            ForEach(MeditationSettings.intervals, id: \.self) {
                                Text($0 == 0 ? "None" : "Every \($0) min").tag($0)
                            }
                        }
                    }
                }
                Section {
                    Toggle("Music from archive.org", isOn: $music)
                    Picker("Music style", selection: $musicStyle) {
                        Text("Automatic").tag("auto")
                        ForEach(MusicStyle.allCases, id: \.rawValue) { Text($0.title).tag($0.rawValue) }
                    }
                } footer: {
                    Text("Public domain, CC0 and CC BY music only, streamed when you start a run. Takes effect next run.")
                }
                Section {
                    Toggle("Voice guidance", isOn: $voice)
                    Toggle("Cartoon animation", isOn: $cartoon)
                }
                Section {
                    Picker("Tips", selection: $styleRaw) {
                        ForEach(CoachingStyle.allCases, id: \.rawValue) { Text($0.title).tag($0.rawValue) }
                    }
                    Picker("Voice speed", selection: $speed) {
                        Text("Slow").tag(0.85)
                        Text("Normal").tag(0.95)
                        Text("Fast").tag(1.1)
                    }
                } header: {
                    Text("Coaching style")
                } footer: {
                    Text("Safety only plays just the cues that prevent injury or loss of focus. Changes apply right now. Pause first if you like.")
                }
            }
            .navigationTitle("\(entry.name) settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
        }
    }
}
