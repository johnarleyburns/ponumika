import SwiftUI
import PonumikaCore
import PonumikaExercises

/// Settings, as in the prototype: Units, Coaching, Training equipment, Meditation, Progress, Sound.
struct SettingsView: View {
    @AppStorage("units.weight") private var unitRaw = WeightUnit.lb.rawValue
    @AppStorage("coach.style") private var styleRaw = CoachingStyle.full.rawValue
    @AppStorage("coach.speed") private var speed = 0.95
    @AppStorage("equip.selected") private var equipment = ""
    @AppStorage("med.guided") private var medGuided = true
    @AppStorage("med.interval") private var medInterval = 0
    @AppStorage("progress.wakingHours") private var waking = 16
    @AppStorage("sfx.off") private var sfxOff = false
    private let library = try? ExerciseLibrary.bundled()

    private var selected: Set<String> {
        get { Set(equipment.split(separator: ",").map(String.init)) }
    }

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
                    Text("Coaching")
                } footer: {
                    Text("Safety only plays just the cues that prevent injury or loss of focus.")
                }
                if let library {
                    Section {
                        NavigationLink {
                            EquipmentList(types: library.equipmentTypes.filter { $0 != "body only" },
                                          selected: selected, toggle: toggle)
                        } label: {
                            HStack {
                                Text("Equipment").font(tk.body)
                                Spacer()
                                Text(selected.isEmpty ? "Everything" : "\(selected.count) selected")
                                    .font(tk.body).foregroundStyle(.secondary)
                            }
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
                Section {
                    Stepper(value: $waking, in: 8...20) {
                        VStack(alignment: .leading, spacing: 0) {
                            Text("Waking hours per day: \(waking)").font(tk.body)
                            Text("Used for the Uncategorized slice").font(tk.caption).foregroundStyle(.secondary)
                        }
                    }
                } header: {
                    Text("Progress")
                }
                Section {
                    Toggle("Cue sounds", isOn: Binding(get: { !sfxOff }, set: { sfxOff = !$0 }))
                    ForEach(SoundSample.all) { s in
                        Button { SoundPlayer.shared.play(.start, activityID: s.activityID, ignoringMute: true) } label: {
                            HStack {
                                Text(s.name).font(tk.body)
                                Spacer()
                                Text("Play").font(tk.caption).foregroundStyle(.secondary)
                            }
                        }
                        .foregroundStyle(.primary)
                    }
                } header: {
                    Text("Sound")
                } footer: {
                    Text("Each activity has its own sound. No sound? Turn off the silent switch and raise the media volume.")
                }
            }
            .navigationTitle("Settings")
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
