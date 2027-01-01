import SwiftUI
import PonumikaCore
import PonumikaExercises

/// Preferences, as in the prototype: units, training equipment, meditation.
struct PreferencesView: View {
    @AppStorage("units.weight") private var unitRaw = WeightUnit.lb.rawValue
    @AppStorage("equip.selected") private var equipment = ""
    @AppStorage("hr.max") private var maxHR = HeartZones.defaultMax
    @AppStorage("hr.watch") private var heartFromWatch = true
    @AppStorage("med.guided") private var medGuided = true
    @AppStorage("med.interval") private var medInterval = 0
    private let library = StrengthToday.library

    private var selected: Set<String> { Set(equipment.split(separator: ",").map(String.init)) }

    private func toggle(_ type: String) {
        var s = selected
        if s.contains(type) { s.remove(type) } else { s.insert(type) }
        equipment = s.sorted().joined(separator: ",")
    }

    var body: some View {
        withTokens { tk in
            List {
                Section("Units") {
                    Picker("Weight", selection: $unitRaw) {
                        ForEach(WeightUnit.allCases, id: \.rawValue) { Text($0.title).tag($0.rawValue) }
                    }
                    .pickerStyle(.segmented)
                }
                Section("Heart rate") {
                    NavigationLink { MaxHeartRateView() } label: {
                        DoorLabel(symbol: "heart", title: "Max heart rate", detail: "\(maxHR) bpm", tokens: tk)
                    }
                    Toggle("Measure with Apple Watch", isOn: $heartFromWatch)
                    NavigationLink { HeartStrapView() } label: {
                        DoorLabel(symbol: "sensor", title: "Heart-rate strap", detail: HeartStrap.shared.pairedName, tokens: tk)
                    }
                }
                if let library {
                    Section {
                        NavigationLink {
                            EquipmentList(types: library.equipmentTypes.filter { $0 != "body only" },
                                          selected: selected, toggle: toggle)
                        } label: {
                            DoorLabel(symbol: "dumbbell", title: "Equipment",
                                      detail: selected.isEmpty ? "Everything" : "\(selected.count) selected", tokens: tk)
                        }
                    } header: {
                        Text("Training")
                    } footer: {
                        Text("Strength lists only exercises that need no equipment or the equipment you pick.")
                    }
                }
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
            .font(tk.body)
            .navigationTitle("Preferences")
        }
    }
}

/// The highest heart rate, and the zones that follow from it.
private struct MaxHeartRateView: View {
    @AppStorage("hr.max") private var maxHR = HeartZones.defaultMax

    var body: some View {
        withTokens { tk in
            List {
                Section {
                    Stepper("\(maxHR) bpm", value: $maxHR, in: HeartZones.maxRange)
                } footer: {
                    Text("Set the highest heart rate you have measured. \(HeartZones.defaultMax) is only a starting value, not yours.")
                }
                Section("Zones") {
                    ForEach(1...5, id: \.self) { z in
                        let r = HeartZones.range(zone: z, max: maxHR)
                        HStack {
                            VStack(alignment: .leading, spacing: 0) {
                                Text("Z\(z) \(HeartZones.names[z - 1])")
                                Text("\(z * 10 + 40)–\(z * 10 + 50)% of max").font(tk.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text("\(r.lowerBound)–\(r.upperBound)").monospacedDigit().foregroundStyle(.secondary)
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
            }
            .font(tk.body)
            .navigationTitle("Max heart rate")
            .onChange(of: maxHR) { _, _ in PlanSync.shared.sendSettings() }
        }
    }
}

/// How much the coach says, and how fast.
struct CoachingSettingsView: View {
    @AppStorage("coach.style") private var styleRaw = CoachingStyle.full.rawValue
    @AppStorage("coach.speed") private var speed = 0.95
    @AppStorage("run.voice") private var voice = true

    var body: some View {
        withTokens { tk in
            List {
                Section {
                    Picker("Tips", selection: $styleRaw) {
                        ForEach(CoachingStyle.allCases, id: \.rawValue) { Text($0.title).tag($0.rawValue) }
                    }
                } footer: {
                    Text("Safety only plays just the cues that prevent injury or loss of focus.")
                }
                Section("Voice") {
                    Toggle("Voice guidance", isOn: $voice)
                    Picker("Voice speed", selection: $speed) {
                        Text("Slow").tag(0.85)
                        Text("Normal").tag(0.95)
                        Text("Fast").tag(1.1)
                    }
                }
            }
            .font(tk.body)
            .navigationTitle("Tips and voice")
        }
    }
}

/// Music and the sounds that mark a start, a change and the end.
struct SoundSettingsView: View {
    @AppStorage("music.style") private var musicStyle = "auto"
    @AppStorage("sfx.off") private var sfxOff = false

    var body: some View {
        withTokens { tk in
            List {
                Section {
                    RunAudioPicker(title: "During an activity")
                    Picker("Music style", selection: $musicStyle) {
                        Text("Automatic").tag("auto")
                        ForEach(MusicStyle.allCases, id: \.rawValue) { Text($0.title).tag($0.rawValue) }
                    }
                } header: {
                    Text("What you hear")
                } footer: {
                    Text("Music: public domain, CC0 and CC BY only, streamed from archive.org when you start. Audiobooks and podcasts go on where you stopped.")
                }
                Section {
                    Toggle("Cue sounds", isOn: Binding(get: { !sfxOff }, set: { sfxOff = !$0 }))
                    ForEach(SoundSample.all) { s in
                        Button { SoundPlayer.shared.play(.start, activityID: s.activityID, ignoringMute: true) } label: {
                            HStack {
                                Text(s.name)
                                Spacer()
                                Image(systemName: "play.fill").foregroundStyle(tk.accent).accessibilityHidden(true)
                            }
                        }
                        .foregroundStyle(.primary)
                        .accessibilityLabel("Play \(s.name)")
                    }
                } header: {
                    Text("Cues")
                } footer: {
                    Text("No sound? Turn off the silent switch and raise the media volume.")
                }
            }
            .font(tk.body)
            .navigationTitle("Sound")
        }
    }
}

private struct EquipmentList: View {
    let types: [String]
    let selected: Set<String>
    let toggle: (String) -> Void
    @State private var local: Set<String> = []

    var body: some View {
        List(types, id: \.self) { t in
            Button {
                toggle(t)
                if local.contains(t) { local.remove(t) } else { local.insert(t) }
            } label: {
                HStack {
                    Text(t.capitalized)
                    Spacer()
                    if local.contains(t) { Image(systemName: "checkmark").accessibilityLabel("Selected") }
                }
            }
            .foregroundStyle(.primary)
        }
        .navigationTitle("Equipment")
        .onAppear { local = selected }
    }
}

/// One sound per kind of activity, for the test list.
private struct SoundSample: Identifiable {
    let name: String
    let activityID: String
    var id: String { activityID }

    static let all: [SoundSample] = [
        .init(name: "Boxing bell", activityID: "box"),
        .init(name: "Yoga gong", activityID: "yoga"),
        .init(name: "Strength beep", activityID: "str"),
        .init(name: "Cardio tick", activityID: "run"),
        .init(name: "Cooking ding", activityID: "cook"),
        .init(name: "Laundry buzzer", activityID: "laundry"),
        .init(name: "Focus chime", activityID: "study"),
    ]
}
