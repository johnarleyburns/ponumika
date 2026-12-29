import SwiftUI
import PonumikaCore
import PonumikaExercises
import PonumikaYoga

/// More: the places that are not a daily action. Rows are added as features land.
struct MoreView: View {
    var body: some View {
        NavigationStack {
            List {
                NavigationLink("Exercises") { ExerciseBrowserView() }
                NavigationLink("Credits") { CreditsView() }
            }
            .navigationTitle("More")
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
