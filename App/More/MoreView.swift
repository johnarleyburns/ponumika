import SwiftUI
import PonumikaCore
import PonumikaExercises
import PonumikaYoga

/// More, as in the prototype: grouped rows with an icon, a title and a line of what is inside.
struct MoreView: View {
    let customs: CustomActivityStore
    let history: HistoryStore
    @State private var adding = false
    @State private var supporter = SupporterStore()
    private let yogaCount = (try? YogaLibrary.bundled())?.poseCount
    private let exerciseCount = (try? ExerciseLibrary.bundled())?.search("", muscle: nil, limit: 100_000).count

    var body: some View {
        NavigationStack {
            withTokens { tk in
                List {
                    Section("Your activities") {
                        Button { adding = true } label: {
                            row(tk, icon: "plus", title: "New activity", detail: "Judo, tai chi, a painting class",
                                count: customs.items.count)
                        }
                        .foregroundStyle(.primary)
                        ForEach(customs.items) { a in
                            Text(a.name).font(tk.body)
                                .swipeActions { Button("Remove", role: .destructive) { customs.remove(id: a.id) } }
                        }
                    }
                    Section {
                        NavigationLink { SettingsView() } label: {
                            row(tk, icon: "gearshape", title: "Settings", detail: "Units, coaching, equipment, sounds", count: nil)
                        }
                    }
                    Section {
                        NavigationLink { SupporterView(store: supporter) } label: {
                            row(tk, icon: "heart", title: supporter.isSupporter ? "Supporter" : "Support Ponumika",
                                detail: supporter.isSupporter ? "Thank you" : "Optional, once, unlocks nothing", count: nil)
                        }
                    }
                    Section("Activities") {
                        NavigationLink { ActivityDefaultsView() } label: {
                            row(tk, icon: "arrow.counterclockwise", title: "Activity defaults",
                                detail: "Lengths remembered for next time", count: ActivityDefaultsView.rememberedCount())
                        }
                    }
                    Section("Your libraries") {
                        NavigationLink { ExerciseBrowserView() } label: {
                            row(tk, icon: "dumbbell", title: "Strength library",
                                detail: "Exercises, how to do them", count: exerciseCount)
                        }
                    }
                    Section {
                        NavigationLink { YogaBrowserView() } label: {
                            row(tk, icon: "figure.yoga", title: "Yoga library",
                                detail: "Poses and routines", count: yogaCount)
                        }
                    }
                    Section("Your data") {
                        NavigationLink { DataView(history: history) } label: {
                            row(tk, icon: "tray.full", title: "Data and export",
                                detail: "Your history, as a file you keep", count: history.records.count)
                        }
                        NavigationLink { SourcesView() } label: {
                            row(tk, icon: "books.vertical", title: "Sources and citations",
                                detail: "Where each tip comes from", count: SourcesView.items.count)
                        }
                    }
                    Section("About") {
                        NavigationLink { AboutView() } label: {
                            row(tk, icon: "info.circle", title: "About Ponumika", detail: "Version and licence", count: nil)
                        }
                        NavigationLink { CreditsView() } label: {
                            row(tk, icon: "heart", title: "Credits", detail: "Where the data comes from, and its licences", count: nil)
                        }
                        Label {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Private by design").font(tk.body)
                                Text("No account, no tracking, no ads. Everything stays on this device.")
                                    .font(tk.caption).foregroundStyle(.secondary)
                            }
                        } icon: { Image(systemName: "lock").foregroundStyle(tk.accent) }
                    }
                }
                .navigationTitle("More")
                .sheet(isPresented: $adding) { NewActivityView(store: customs) }
            }
        }
    }

    private func row(_ tk: Tokens, icon: String, title: String, detail: String, count: Int?) -> some View {
        HStack {
            Label {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(tk.body)
                    Text(detail).font(tk.caption).foregroundStyle(.secondary)
                }
            } icon: { Image(systemName: icon).foregroundStyle(tk.accent) }
            if let count {
                Spacer()
                Text("\(count)").font(tk.body).foregroundStyle(.secondary)
            }
        }
    }
}

/// Browse the exercise library: search, filter by muscle, read how to do one.
struct ExerciseBrowserView: View {
    @State private var query = ""
    @State private var muscle: String?
    private let library = try? ExerciseLibrary.bundled()

    var body: some View {
        withTokens { tk in
            if let library {
                List(library.search(query, muscle: muscle, limit: 300)) { e in
                    NavigationLink {
                        ExerciseDetailView(exercise: e)
                    } label: {
                        VStack(alignment: .leading, spacing: Space.s1) {
                            Text(e.name).font(tk.body)
                            Text(e.primaryMuscles.joined(separator: ", ")).font(tk.caption).foregroundStyle(.secondary)
                        }
                    }
                }
                .searchable(text: $query)
                .toolbar {
                    ToolbarItem(placement: .primaryAction) {
                        Menu("Muscle") {
                            Button("All") { muscle = nil }
                            ForEach(library.muscles, id: \.name) { m in
                                Button("\(m.name) (\(m.count))") { muscle = m.name }
                            }
                        }
                    }
                }
                .navigationTitle(muscle ?? "Exercises")
            } else {
                ContentUnavailableView("Exercises unavailable", systemImage: "exclamationmark.triangle")
            }
        }
    }
}

struct ExerciseDetailView: View {
    let exercise: ExerciseSummary

    var body: some View {
        withTokens { tk in
            List {
                Section("Works") {
                    Text(exercise.primaryMuscles.joined(separator: ", ")).font(tk.body)
                    if !exercise.secondaryMuscles.isEmpty {
                        Text("Also: " + exercise.secondaryMuscles.joined(separator: ", "))
                            .font(tk.caption).foregroundStyle(.secondary)
                    }
                    if let equipment = exercise.equipment { Text(equipment).font(tk.caption).foregroundStyle(.secondary) }
                }
                if !exercise.instructions.isEmpty {
                    Section("How") {
                        ForEach(Array(exercise.instructions.enumerated()), id: \.offset) { _, step in
                            Text(step).font(tk.body)
                        }
                    }
                }
                Section {
                    Text("Source: Free Exercise DB++")
                        .font(tk.caption).foregroundStyle(.secondary)
                }
            }
            .navigationTitle(exercise.name)
        }
    }
}

/// Where the data comes from, and under which licences.
struct CreditsView: View {
    var body: some View {
        withTokens { tk in
            List {
                Section("Exercises") {
                    Text("Free Exercise DB++ (GPL-3.0).").font(tk.body)
                }
                Section("Yoga") {
                    Text(YogaLibrary.credit).font(tk.body)
                }
            }
            .navigationTitle("Credits")
        }
    }
}
