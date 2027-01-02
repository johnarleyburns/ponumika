import SwiftUI
import PonumikaCore

/// The run screen, as in the web prototype: back and settings on top, the big clock,
/// a thin progress bar, the moving figure on its activity's colour, one line of guidance
/// with its source behind ⓘ, one Pause button and a quiet End. Then "Nice." and Done.
struct RunView: View {
    let plan: RunPlan
    let history: HistoryStore
    @State private var session: RunSession
    @State private var showSettings = false
    @State private var source: Tip?
    /// Set when the run is over and was long enough to keep.
    @State private var summary: Int?
    @State private var heart: HeartSummary?
    @AppStorage("run.cartoon") private var cartoon = true
    @AppStorage("run.voice") private var voice = true
    @AppStorage("run.music") private var music = false
    @AppStorage("run.book") private var book = false
    @AppStorage("run.podcast") private var podcast = false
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
            Group {
                if let summary {
                    RunSummary(entry: plan.entry, seconds: summary, heart: heart, records: history.records, tokens: tk) { dismiss() }
                } else {
                    TimelineView(.animation(minimumInterval: reduceMotion ? 1.0 : 1.0 / 30)) { context in
                        content(tk, now: context.date)
                    }
                    .heartRate(plan.entry, paused: session.state == .paused)
                }
            }
            .background(Color(.systemGroupedBackground).ignoresSafeArea())
        }
        .onAppear {
            setScreenStaysOn(true)
            SoundPlayer.shared.play(.start, activityID: plan.entry.id)
            if speaks, let first = guidance.schedule.current(elapsed: 0) { Speaker.shared.say(first.tip.text) }
            if plan.entry.mode != .voice, let spoken = RunAudio.current.spoken {
                NowListening.resume(spoken)
            } else if music, plan.entry.mode != .voice {
                MusicPlayer.shared.volume = speaks ? 0.5 : 1
                RadioPlayer.shared.volume = speaks ? 0.5 : 1
                if musicStyle == "radio" {
                    if !RadioPlayer.shared.isPlaying { RadioPlayer.shared.toggle() }
                } else if musicStyle == "apple" {
                    AppleMusic.shared.playForActivity()
                } else if musicStyle == "mine" {
                    MusicPlayer.shared.startMine()
                } else {
                    let style = MusicStyle(rawValue: musicStyle) ?? MusicStyle.defaultStyle(for: plan.entry.id)
                    Task { await MusicPlayer.shared.start(style: style) }
                }
            }
        }
        .onDisappear {
            setScreenStaysOn(false)
            Speaker.shared.stop()
            MusicPlayer.shared.stop()
            AppleMusic.shared.stop()
            RadioPlayer.shared.stop()
            if RunAudio.current.spoken != nil { NowListening.pauseSpoken() }
        }
        .sheet(item: $source) { tip in
            withTokens { TipSourceSheet(tip: tip, tokens: $0) }.presentationDetents([.medium])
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
                    .foregroundStyle(.primary)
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
                .padding(.horizontal, Space.s1)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 180, maxHeight: 340)
                .background(tk.scene(for: plan.entry),
                            in: RoundedRectangle(cornerRadius: tk.cardRadius, style: .continuous))
                .overlay(alignment: .topTrailing) {
                    HStack(spacing: 0) {
                        sceneButton(cartoon ? "figure.run" : "figure.stand", "Cartoon animation", on: cartoon, tk) { cartoon.toggle() }
                        if plan.entry.mode != .voice {
                            sceneButton(voice ? "speaker.wave.2.fill" : "speaker.slash.fill", "Voice guidance", on: voice, tk) { voice.toggle() }
                        }
                    }
                }

            HeartLine(now: now, tokens: tk)

            TipCard(tip: tip, finished: finished, tokens: tk) { source = $0 }
                .frame(minHeight: 72, alignment: .center)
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

            if book || podcast, plan.entry.mode != .voice { MiniBookPlayer(tokens: tk) }
            else if music, plan.entry.mode != .voice {
                if musicStyle == "radio" { RadioBar(tokens: tk) } else if musicStyle == "apple" { AppleMusicBar(tokens: tk) } else { MiniMusicPlayer(tokens: tk) }
            }

            Spacer(minLength: 0)

            Button { finished ? finish(at: Date()) : toggle(at: Date()) } label: {
                Text(finished ? "Done" : (paused ? "Resume" : "Pause"))
                    .font(tk.bodyStrong)
                    .foregroundStyle(Color(.systemBackground))
                    .frame(maxWidth: .infinity, minHeight: tk.ctaHeight)
                    .background(tk.accent, in: Capsule())
            }
            .buttonStyle(.plain)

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

    private func sceneButton(_ symbol: String, _ label: String, on: Bool, _ tk: Tokens,
                             action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol).font(tk.body)
                .foregroundStyle(tk.onGradient)
                .frame(width: 36, height: 36)
                .background(.black.opacity(0.35), in: Circle())
                .frame(minWidth: tk.tapTarget, minHeight: tk.tapTarget)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityValue(on ? "On" : "Off")
    }

    private func toggle(at now: Date) {
        switch session.state {
        case .running: session.pause(at: now)
        case .paused: session.resume(at: now)
        case .finished: break
        }
    }

    /// Ends the run. A minute or more is kept in history and gets its summary;
    /// less was a tap by accident, and the screen just closes.
    private func finish(at now: Date) {
        heart = HeartRate.shared.finish() ?? heart
        session.finish(at: now)
        let seconds = session.elapsed(at: now)
        guard seconds >= RunRecord.minimumSeconds else { return dismiss() }
        history.record(session, at: now, heart: heart)
        Speaker.shared.stop()
        MusicPlayer.shared.stop()
        AppleMusic.shared.stop()
        RadioPlayer.shared.stop()
        if RunAudio.current.spoken != nil { NowListening.pauseSpoken() }
        summary = seconds
    }

    private func setScreenStaysOn(_ on: Bool) {
        #if os(iOS)
        UIApplication.shared.isIdleTimerDisabled = on
        #endif
    }
}

/// One line of guidance. ⓘ shows where it comes from, or that it has no source yet.
private struct TipCard: View {
    let tip: TimedTip?
    let finished: Bool
    let tokens: Tokens
    let showSource: (Tip) -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: Space.s1) {
            if finished {
                Text("Done.").font(tokens.bodyStrong)
            } else if let tip {
                Text(tip.tip.text)
                    .font(tokens.body)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                Button { showSource(tip.tip) } label: {
                    Image(systemName: tip.tip.source == nil ? "exclamationmark.triangle" : "info.circle")
                        .font(tokens.body)
                        .foregroundStyle(tip.tip.source == nil ? tokens.caution : Color.secondary)
                        .frame(minWidth: tokens.tapTarget, minHeight: tokens.tapTarget)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(tip.tip.source == nil ? "No source yet" : "Source")
            }
        }
        .animation(reduceMotion ? nil : .easeInOut(duration: Motion.duration), value: tip?.tip.text)
    }
}

private struct TipSourceSheet: View {
    let tip: Tip
    let tokens: Tokens
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section { Text(tip.text).font(tokens.body) }
                Section {
                    if let source = tip.source {
                        if let url = source.url {
                            Link(source.title, destination: url).font(tokens.body)
                        } else {
                            Text(source.title).font(tokens.body)
                        }
                    } else {
                        CautionLine(text: "No source yet: general guidance", tokens: tokens)
                    }
                }
            }
            .navigationTitle("Source")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
        }
    }
}

/// After a run: the figure, "Nice.", how long it was, Done.
struct RunSummary: View {
    let entry: CatalogEntry
    let seconds: Int
    var heart: HeartSummary?
    let records: [RunRecord]
    let tokens: Tokens
    let done: () -> Void

    /// Nothing when this one was too short to be kept.
    private var awards: [Award] {
        guard seconds >= RunRecord.minimumSeconds else { return [] }
        return Awards.justEarned(records: records) { $0 == entry.id ? entry.name : nil }
    }

    var body: some View {
        VStack(spacing: Space.s4) {
            FigureCard(entry: entry, title: "Nice.", line: DurationText.short(seconds: seconds), tokens: tokens)
            if let heart {
                HStack(spacing: Space.s4) {
                    LabeledContent("Average heart rate", value: "\(heart.average)")
                    LabeledContent("Highest", value: "\(heart.highest)")
                }
                .font(tokens.body)
            }
            ForEach(awards) { a in
                Label(a.title, systemImage: "medal").font(tokens.bodyStrong).foregroundStyle(tokens.accent)
            }
            Button(action: done) {
                Text("Done").font(tokens.bodyStrong)
                    .foregroundStyle(Color(.systemBackground))
                    .frame(maxWidth: .infinity, minHeight: tokens.ctaHeight)
                    .background(tokens.accent, in: Capsule())
            }
            .buttonStyle(.plain)
            Spacer(minLength: 0)
        }
        .padding(Space.s4)
        .frame(maxWidth: tokens.contentWidth)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

/// Settings that apply right now, as in the prototype's "Activity settings" sheet.
private struct RunSettingsSheet: View {
    let entry: CatalogEntry
    @AppStorage("run.cartoon") private var cartoon = true
    @AppStorage("run.voice") private var voice = true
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
                    RunAudioPicker(title: "Listen to")
                    MusicStylePicker()
                } footer: {
                    Text("Free music is public domain, CC0 or CC BY, streamed when you start. Audiobook goes on with the last book you heard, recorded or read aloud; podcasts go on where you stopped. Takes effect next run.")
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
