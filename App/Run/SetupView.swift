import SwiftUI
import PonumikaCore

/// Before a run, as in the web prototype: a banner with the activity's figure,
/// the settings in grouped rows, "Use these settings next time" and one Start.
struct SetupView: View {
    let entry: CatalogEntry
    let start: (LengthChoice) -> Void
    @Environment(\.dismiss) private var dismiss
    @AppStorage("run.cartoon") private var cartoon = true
    @AppStorage("run.voice") private var voice = true
    @AppStorage("run.music") private var music = false
    @AppStorage("music.style") private var musicStyle = "auto"
    @AppStorage("coach.style") private var styleRaw = CoachingStyle.full.rawValue
    @AppStorage("med.guided") private var medGuided = true
    @AppStorage("med.interval") private var medInterval = 0
    @AppStorage private var remembered: Int
    @State private var choice: LengthChoice
    @State private var remember = true

    init(entry: CatalogEntry, preferredMinutes: Int? = nil, start: @escaping (LengthChoice) -> Void) {
        self.entry = entry
        self.start = start
        let key = "setup.length.\(entry.id)"
        _remembered = AppStorage(wrappedValue: 0, key)
        let saved = UserDefaults.standard.integer(forKey: key)
        let offered = RunSetup.choices(for: entry.id)
        let preferred = preferredMinutes.map { LengthChoice.minutes($0) }.flatMap { offered.contains($0) ? $0 : nil }
        _choice = State(initialValue: preferred ?? Self.choice(from: saved) ?? RunSetup.defaultChoice(for: entry.id))
    }

    /// Stored as minutes, -1 for "Until I end"; 0 means nothing saved.
    private static func choice(from stored: Int) -> LengthChoice? {
        if stored == -1 { return .untilIEnd }
        return stored > 0 ? .minutes(stored) : nil
    }

    private static func stored(_ choice: LengthChoice) -> Int {
        switch choice {
        case .minutes(let m): return m
        case .untilIEnd: return -1
        }
    }

    var body: some View {
        withTokens { tk in
            VStack(spacing: Space.s4) {
                HStack {
                    Button { dismiss() } label: {
                        Image(systemName: "chevron.left").frame(minWidth: tk.tapTarget, minHeight: tk.tapTarget)
                    }
                    .accessibilityLabel("Back")
                    Spacer()
                    Text(entry.name).font(tk.bodyStrong).accessibilityAddTraits(.isHeader)
                    Spacer()
                    Color.clear.frame(width: tk.tapTarget, height: tk.tapTarget)
                }
                .foregroundStyle(tk.accent)

                ActivityFigure(id: entry.figureID)
                    .padding(Space.s3)
                    .frame(maxWidth: .infinity)
                    .frame(height: 140 * tk.scale)
                    .background(tk.gradient(for: entry),
                                in: RoundedRectangle(cornerRadius: tk.cardRadius, style: .continuous))

                VStack(spacing: 0) {
                    HStack {
                        Label("Length", systemImage: "timer")
                        Spacer()
                        Picker("Length", selection: $choice) {
                            ForEach(RunSetup.choices(for: entry.id), id: \.self) { Text($0.title).tag($0) }
                        }
                        .labelsHidden()
                    }
                    .padding(.horizontal, Space.s4)
                    .frame(minHeight: tk.ctaHeight)
                    if entry.id == "med" {
                        Divider().padding(.leading, Space.s4)
                        HStack {
                            Label("Guidance", systemImage: "bell")
                            Spacer()
                            Picker("Guidance", selection: $medGuided) {
                                Text("Guided").tag(true)
                                Text("Silent").tag(false)
                            }
                            .labelsHidden()
                        }
                        .padding(.horizontal, Space.s4)
                        .frame(minHeight: tk.ctaHeight)
                        Divider().padding(.leading, Space.s4)
                        HStack {
                            Label("Interval bell", systemImage: "bell.badge")
                            Spacer()
                            Picker("Interval bell", selection: $medInterval) {
                                ForEach(MeditationSettings.intervals, id: \.self) {
                                    Text($0 == 0 ? "None" : "Every \($0) min").tag($0)
                                }
                            }
                            .labelsHidden()
                        }
                        .padding(.horizontal, Space.s4)
                        .frame(minHeight: tk.ctaHeight)
                    }
                    Divider().padding(.leading, Space.s4)
                    HStack {
                        Label("Audio", systemImage: "headphones")
                        Spacer()
                        Picker("Audio", selection: $music) {
                            Text("Tones only").tag(false)
                            Text("Music").tag(true)
                        }
                        .labelsHidden()
                    }
                    .padding(.horizontal, Space.s4)
                    .frame(minHeight: tk.ctaHeight)
                    if music {
                        Divider().padding(.leading, Space.s4)
                        HStack {
                            Label("Music style", systemImage: "music.note")
                            Spacer()
                            Picker("Music style", selection: $musicStyle) {
                                Text("Automatic").tag("auto")
                                ForEach(MusicStyle.allCases, id: \.rawValue) { Text($0.title).tag($0.rawValue) }
                            }
                            .labelsHidden()
                        }
                        .padding(.horizontal, Space.s4)
                        .frame(minHeight: tk.ctaHeight)
                    }
                    Divider().padding(.leading, Space.s4)
                    Toggle(isOn: $voice) { Label("Voice guidance", systemImage: "speaker.wave.2") }
                        .padding(.horizontal, Space.s4)
                        .frame(minHeight: tk.ctaHeight)
                    Divider().padding(.leading, Space.s4)
                    Toggle(isOn: $cartoon) { Label("Cartoon animation", systemImage: "figure.run") }
                        .padding(.horizontal, Space.s4)
                        .frame(minHeight: tk.ctaHeight)
                    Divider().padding(.leading, Space.s4)
                    HStack {
                        Label("Coaching style", systemImage: "text.bubble")
                        Spacer()
                        Picker("Coaching style", selection: $styleRaw) {
                            ForEach(CoachingStyle.allCases, id: \.rawValue) { Text($0.title).tag($0.rawValue) }
                        }
                        .labelsHidden()
                    }
                    .padding(.horizontal, Space.s4)
                    .frame(minHeight: tk.ctaHeight)
                }
                .font(tk.body)
                .background(Color(.secondarySystemGroupedBackground),
                            in: RoundedRectangle(cornerRadius: tk.cardRadius, style: .continuous))

                Spacer(minLength: 0)

                HStack(spacing: Space.s4) {
                    Toggle(isOn: $remember) {
                        Text("Use these settings next time").font(tk.caption)
                    }
                    .toggleStyle(.switch)
                    .frame(maxWidth: 200 * tk.scale)
                    Button {
                        if remember { remembered = Self.stored(choice) }
                        start(choice)
                    } label: {
                        Text("Start").font(tk.bodyStrong).frame(maxWidth: .infinity, minHeight: tk.ctaHeight)
                    }
                    .buttonStyle(.glassProminent)
                    .tint(tk.accent)
                    .accessibilityLabel("Start \(entry.name), \(choice.title)")
                }
            }
            .padding(.horizontal, Space.s4)
            .padding(.bottom, Space.s3)
            .frame(maxWidth: tk.contentWidth)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(.systemGroupedBackground).ignoresSafeArea())
        }
    }
}
