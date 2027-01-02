import SwiftUI
import PonumikaCore
import PonumikaExercisePhotos
import PonumikaExercises
import PonumikaYoga

/// More, as in the prototype's calm design: Find, then six doors with one or two words each.
struct MoreView: View {
    let customs: CustomActivityStore
    let history: HistoryStore
    @State private var supporter = SupporterStore()
    @State private var query = ""
    @State private var running: RunPlan?
    @Environment(\.horizontalSizeClass) private var sizeClass
    private let library = StrengthToday.library
    private let yoga = try? YogaLibrary.bundled()

    var body: some View {
        NavigationStack {
            withTokens { tk in
                List {
                    if query.trimmingCharacters(in: .whitespaces).isEmpty {
                        door("figure.run", "Activities", tk) { ActivitiesHub(customs: customs) }
                        door("books.vertical", "Library", tk) { LibraryHub() }
                        door("graduationcap", "Coach", tk) { CoachHub(history: history) }
                        door("slider.horizontal.3", "Sound", tk) { SoundSettingsView() }
                        door("tray.full", "Data", tk) { DataView(history: history) }
                        door("gearshape", "Settings", tk) { SettingsHub(supporter: supporter) }
                    } else {
                        results(tk)
                    }
                }
                .navigationTitle(supporter.isSupporter ? "More ♥" : "More")
                .toolbarTitleDisplayMode(sizeClass == .regular ? .large : .inlineLarge)
                .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "Find")
                .fullScreenCover(item: $running) { RunDestination(plan: $0, history: history, skipSetup: true) }
            }
        }
    }

    private func door<Page: View>(_ symbol: String, _ title: String, _ tk: Tokens,
                                  @ViewBuilder to destination: @escaping () -> Page) -> some View {
        NavigationLink { destination() } label: { DoorLabel(symbol: symbol, title: title, tokens: tk) }
    }

    /// Find looks through pages, activities, exercises and poses.
    @ViewBuilder private func results(_ tk: Tokens) -> some View {
        let q = query.trimmingCharacters(in: .whitespaces)
        let activities = (ActivityCatalog.all + customs.items.map(\.entry)).filter { $0.name.localizedCaseInsensitiveContains(q) }
        let exercises = library?.search(q, limit: 15) ?? []
        let poses = (yoga?.allPoses ?? []).filter {
            $0.name.localizedCaseInsensitiveContains(q) || $0.sanskrit.localizedCaseInsensitiveContains(q)
        }.prefix(15)
        let pages = MorePage.allCases.filter { $0.matches(q) }
        if !pages.isEmpty {
            Section("Pages") {
                ForEach(pages, id: \.self) { page in
                    NavigationLink(page.title) { destination(page) }.font(tk.body)
                }
            }
        }
        if !activities.isEmpty {
            Section("Activities") {
                ForEach(activities) { e in
                    Button { running = RememberedLength.plan(for: e) } label: {
                        HStack(spacing: Space.s3) {
                            ActivityThumb(entry: e, tokens: tk)
                            Text(e.name).font(tk.body)
                        }
                    }
                    .foregroundStyle(.primary)
                    .accessibilityLabel("Start \(e.name)")
                }
            }
        }
        if !exercises.isEmpty {
            Section("Exercises") {
                ForEach(exercises) { e in NavigationLink(e.name) { ExerciseDetailView(exercise: e) }.font(tk.body) }
            }
        }
        if !poses.isEmpty {
            Section("Poses") {
                ForEach(Array(poses)) { p in NavigationLink(p.name) { YogaPoseView(pose: p) }.font(tk.body) }
            }
        }
        if pages.isEmpty, activities.isEmpty, exercises.isEmpty, poses.isEmpty {
            Text("Nothing found").font(tk.body).foregroundStyle(.secondary)
        }
    }

    @ViewBuilder private func destination(_ page: MorePage) -> some View {
        switch page {
        case .activities: ActivitiesHub(customs: customs)
        case .library: LibraryHub()
        case .coaching: CoachingSettingsView()
        case .readiness: ReadinessView()
        case .goal: GoalView(history: history)
        case .tests: TestsView()
        case .race: RacePlanView(history: history)
        case .research: SourcesView()
        case .sound: SoundSettingsView()
        case .data: DataView(history: history)
        case .preferences: PreferencesView()
        case .about: AboutView(supporter: supporter)
        }
    }
}

/// The pages Find can open, and the words that lead to them.
private enum MorePage: CaseIterable {
    case activities, library, coaching, readiness, goal, tests, race, research, sound, data, preferences, about

    var title: String {
        switch self {
        case .activities: "Activities"
        case .library: "Library"
        case .coaching: "Tips and voice"
        case .readiness: "Readiness"
        case .goal: "Goal"
        case .tests: "Tests"
        case .race: "Race plan"
        case .research: "Research and bibliography"
        case .sound: "Sound"
        case .data: "Data"
        case .preferences: "Preferences"
        case .about: "About and support"
        }
    }

    private var words: String {
        switch self {
        case .activities: "new activity custom saved settings defaults length"
        case .library: "strength exercises yoga poses routines audiobooks books librivox listen music songs files podcasts shows episodes radio stations live"
        case .coaching: "coach coaching tips safety voice speed"
        case .readiness: "coach check-in feel tired sleep hrv resting heart rate health"
        case .goal: "coach goals experience strength muscle endurance calm beginner advanced"
        case .tests: "coach fitness one rep max push-ups pull-ups plank cooper wingate assessment"
        case .race: "coach running 5 km 10 km half marathon triathlon training taper"
        case .research: "sources citations studies evidence"
        case .sound: "music bell cue sounds volume"
        case .data: "export import backup history json"
        case .preferences: "settings units pounds kilograms weight equipment meditation heart rate strap bluetooth watch zones"
        case .about: "supporter privacy licence credits version medical"
        }
    }

    func matches(_ q: String) -> Bool {
        title.localizedCaseInsensitiveContains(q) || words.localizedCaseInsensitiveContains(q)
    }
}

/// A symbol and a title, nothing else.
struct DoorLabel: View {
    let symbol: String
    let title: String
    var detail: String?
    let tokens: Tokens

    var body: some View {
        HStack {
            Label {
                Text(title).font(tokens.body)
            } icon: {
                Image(systemName: symbol).foregroundStyle(tokens.accent)
            }
            if let detail {
                Spacer()
                Text(detail).font(tokens.body).foregroundStyle(.secondary)
            }
        }
    }
}

/// Your own activities, and the lengths kept for each.
private struct ActivitiesHub: View {
    let customs: CustomActivityStore
    @State private var adding = false

    var body: some View {
        withTokens { tk in
            List {
                Section {
                    Button { adding = true } label: { DoorLabel(symbol: "plus", title: "New activity", tokens: tk) }
                        .foregroundStyle(.primary)
                    NavigationLink { ActivityDefaultsView() } label: {
                        DoorLabel(symbol: "arrow.counterclockwise", title: "Saved settings", tokens: tk)
                    }
                }
                if !customs.items.isEmpty {
                    Section("Yours") {
                        ForEach(customs.items) { a in
                            HStack(spacing: Space.s3) {
                                ActivityThumb(entry: a.entry, tokens: tk)
                                Text(a.name).font(tk.body)
                            }
                            .swipeActions { Button("Remove", role: .destructive) { customs.remove(id: a.id) } }
                        }
                    }
                }
            }
            .navigationTitle("Activities")
            .sheet(isPresented: $adding) { NewActivityView(store: customs) }
        }
    }
}

private struct LibraryHub: View {
    private let yogaCount = (try? YogaLibrary.bundled())?.poseCount
    private let exerciseCount = StrengthToday.library?.count

    var body: some View {
        withTokens { tk in
            List {
                Section("Listen") {
                    NavigationLink { MusicLibraryView() } label: {
                        DoorLabel(symbol: "music.note", title: "Music", tokens: tk)
                    }
                    NavigationLink { AudiobooksView() } label: {
                        DoorLabel(symbol: "book", title: "Audiobooks", detail: "LibriVox", tokens: tk)
                    }
                    NavigationLink { ReadBooksView() } label: {
                        DoorLabel(symbol: "text.book.closed", title: "Read with AI", detail: "Gutenberg", tokens: tk)
                    }
                    NavigationLink { PodcastsView() } label: {
                        DoorLabel(symbol: "mic", title: "Podcasts", tokens: tk)
                    }
                    NavigationLink { RadioView() } label: {
                        DoorLabel(symbol: "radio", title: "Radio", tokens: tk)
                    }
                }
                Section("Train") {
                    NavigationLink { ExerciseBrowserView() } label: {
                        DoorLabel(symbol: "dumbbell", title: "Strength", detail: exerciseCount.map(String.init), tokens: tk)
                    }
                    NavigationLink { YogaBrowserView() } label: {
                        DoorLabel(symbol: "figure.yoga", title: "Yoga", detail: yogaCount.map(String.init), tokens: tk)
                    }
                }
            }
            .navigationTitle("Library")
        }
    }
}

private struct SettingsHub: View {
    let supporter: SupporterStore

    var body: some View {
        withTokens { tk in
            List {
                NavigationLink { PreferencesView() } label: { DoorLabel(symbol: "gearshape", title: "Preferences", tokens: tk) }
                NavigationLink { AboutView(supporter: supporter) } label: {
                    DoorLabel(symbol: "heart", title: "About and support",
                              detail: supporter.isSupporter ? "Supporter" : nil, tokens: tk)
                }
            }
            .navigationTitle("Settings")
        }
    }
}

/// Browse the exercise library: search, filter by muscle, read how to do one.
struct ExerciseBrowserView: View {
    @State private var query = ""
    @State private var muscle: String?
    private let library = StrengthToday.library

    var body: some View {
        withTokens { tk in
            if let library {
                List(library.search(query, muscle: muscle, limit: 300)) { e in
                    NavigationLink {
                        ExerciseDetailView(exercise: e)
                    } label: {
                        ExerciseRow(exercise: e, tokens: tk)
                    }
                }
                .searchable(text: $query)
                .toolbar {
                    ToolbarItem(placement: .primaryAction) {
                        Menu("Muscle") {
                            Button("All") { muscle = nil }
                            ForEach(library.muscles, id: \.name) { m in
                                Button("\(MuscleMap.name(m.name)) (\(m.count))") { muscle = m.name }
                            }
                        }
                    }
                }
                .navigationTitle(muscle.map(MuscleMap.name) ?? "Exercises")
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
                Section {
                    VStack(alignment: .leading, spacing: Space.s3) {
                        ExercisePhotoView(exerciseID: exercise.id, name: exercise.name, tokens: tk)
                            .aspectRatio(1.5, contentMode: .fit)
                        MuscleMapView(map: exercise.muscleMap, labels: true, tokens: tk)
                            .frame(maxWidth: 360)
                            .frame(maxWidth: .infinity)
                        MuscleLegend(map: exercise.muscleMap, tokens: tk)
                        let facts = [exercise.equipment, exercise.level, exercise.mechanic].compactMap { $0 }
                        if !facts.isEmpty { Text(facts.joined(separator: " · ")).font(tk.caption).foregroundStyle(.secondary) }
                    }
                }
                if !exercise.instructions.isEmpty {
                    Section("How") {
                        ForEach(Array(exercise.instructions.enumerated()), id: \.offset) { _, step in
                            Text(step).font(tk.body)
                        }
                    }
                }
                Section {
                    Text("Source: Free Exercise DB++").font(tk.caption).foregroundStyle(.secondary)
                    if let photo = ExercisePhoto.photo(forExerciseID: exercise.id) {
                        Text(photo.credit).font(tk.caption).foregroundStyle(.secondary)
                    }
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
                Section {
                    NavigationLink("Where each tip comes from") { SourcesView() }.font(tk.body)
                }
                Section("Exercises") {
                    Text("Free Exercise DB++, public domain (Unlicense).").font(tk.body)
                    Text("Photos: yuhonas/free-exercise-db, public domain (Unlicense).").font(tk.body)
                    DisclosureGroup("Other pictures") {
                        ForEach(ExercisePhoto.otherCredits(), id: \.self) { Text($0).font(tk.caption) }
                    }
                    .font(tk.body)
                }
                Section("Muscle map") {
                    Text("“Muscles front and back” by Patrick J. Lynch, CC BY-SA 4.0. Changed: split into front and back, made grey, one colour layer per muscle.")
                        .font(tk.body)
                    if let link = URL(string: "https://creativecommons.org/licenses/by-sa/4.0/") {
                        Link("CC BY-SA 4.0", destination: link).font(tk.body)
                    }
                }
                Section("Yoga") {
                    Text(YogaLibrary.credit).font(tk.body)
                }
            }
            .navigationTitle("Evidence and credits")
        }
    }
}
