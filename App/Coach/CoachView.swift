import PonumikaCore
import SwiftUI

/// Coach: how you are, what you want, where you stand, and a race if you have one.
struct CoachHub: View {
    let history: HistoryStore
    @AppStorage(CoachPrefs.goalKey) private var goal = CoachGoal.general
    @AppStorage(CoachPrefs.experienceKey) private var experience = CoachExperience.intermediate
    @AppStorage(CoachPrefs.readyKey) private var ready = ""

    var body: some View {
        withTokens { tk in
            List {
                Section {
                    NavigationLink { ReadinessView() } label: {
                        DoorLabel(symbol: "heart", title: "Readiness", detail: CoachPrefs.readiness(from: ready)?.title, tokens: tk)
                    }
                    NavigationLink { GoalView(history: history) } label: {
                        DoorLabel(symbol: "target", title: "Goal", detail: goal.title, tokens: tk)
                    }
                    NavigationLink { TestsView() } label: { DoorLabel(symbol: "ruler", title: "Tests", tokens: tk) }
                    NavigationLink { RacePlanView(history: history) } label: {
                        DoorLabel(symbol: "flag.checkered", title: "Race plan", tokens: tk)
                    }
                    NavigationLink { CoachingSettingsView() } label: {
                        DoorLabel(symbol: "text.bubble", title: "Tips and voice", tokens: tk)
                    }
                }
                Section {
                    NavigationLink { SourcesView() } label: {
                        DoorLabel(symbol: "books.vertical", title: "Research and bibliography",
                                  detail: "\(SourcesView.items.count)", tokens: tk)
                    }
                    NavigationLink { CoachMethodView() } label: {
                        DoorLabel(symbol: "signpost.right", title: "How the coach decides", tokens: tk)
                    }
                } header: {
                    Text("Why you can trust it")
                } footer: {
                    Text("The coach suggests; it never prescribes. Your own plan always wins.")
                }
            }
            .navigationTitle("Coach")
        }
    }
}

struct GoalView: View {
    let history: HistoryStore
    @AppStorage(CoachPrefs.goalKey) private var goal = CoachGoal.general
    @AppStorage(CoachPrefs.experienceKey) private var experience = CoachExperience.intermediate

    var body: some View {
        withTokens { tk in
            List {
                Section("Goal") {
                    Picker("Goal", selection: $goal) {
                        ForEach(CoachGoal.allCases, id: \.self) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                }
                Section {
                    Picker("Experience", selection: $experience) {
                        ForEach(CoachExperience.allCases, id: \.self) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                } header: {
                    Text("Strength experience")
                } footer: {
                    Text("The goal sets reps, sets and rest in strength and leans what Today suggests. New does one set fewer, Experienced one more. You can still change every exercise.")
                }
            }
            .font(tk.body)
            .navigationTitle("Goal")
            .onChange(of: goal) { _, _ in changed() }
            .onChange(of: experience) { _, _ in changed() }
        }
    }

    /// The Watch has its own copy of the goal and of the coming strength days.
    private func changed() {
        PlanSync.shared.sendSettings()
        Task { await StrengthToday.sendToWatch(history: history) }
    }
}

/// What the coach does, in the order it does it. Only what is built.
struct CoachMethodView: View {
    private let steps: [(String, String)] = [
        ("The time.", "Each activity has hours that usually suit it, and some fit weekends better."),
        ("You.", "What you often do around this hour, and the length you usually choose."),
        ("Recovery.", "Strength waits about a day and a half after the last time. A hard workout yesterday makes a walk, yoga or meditation more likely."),
        ("Your goal and your check-in.", "Your goal leans the choice a little. A low day makes it gentler. A high day never forces a hard one."),
        ("The reason.", "Today shows why it chose. Something else shows the next one, and you can start anything you like.")
    ]

    var body: some View {
        withTokens { tk in
            List {
                Section {
                    ForEach(Array(steps.enumerated()), id: \.offset) { i, s in
                        HStack(alignment: .firstTextBaseline, spacing: Space.s3) {
                            Text("\(i + 1)").font(tk.bodyStrong).foregroundStyle(tk.accent).monospacedDigit()
                            VStack(alignment: .leading, spacing: Space.s1) {
                                Text(s.0).font(tk.bodyStrong)
                                Text(s.1).font(tk.body).foregroundStyle(.secondary)
                            }
                        }
                        .accessibilityElement(children: .combine)
                    }
                } footer: {
                    Text("Fixed rules that run on this device. The weights are Parso's own judgment, not a study's. Tips show their study, or say No source yet.")
                }
            }
            .navigationTitle("How it decides")
        }
    }
}
