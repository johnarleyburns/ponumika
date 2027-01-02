import SwiftUI
import PonumikaCore

@main
struct PonumikaApp: App {
    /// Also runs when the system wakes the app for something the Watch sent.
    init() {
        _ = CalendarStore.shared
        _ = CustomActivityStore.shared
    }

    var body: some Scene {
        WindowGroup {
            RootTabs()
        }
        .backgroundTask(.urlSession(PhoneDownloads.sessionID)) { await Downloads.shared.finishInBackground() }
    }
}

/// The phone's tabs. Watch and iPad are not tabs in the app (they are mockups
/// in the web prototype). Calendar, Progress and More arrive in later milestones.
struct RootTabs: View {
    @State private var history = HistoryStore()
    @State private var customs = CustomActivityStore.shared
    @State private var request = LaunchRequest.shared
    @State private var tab = "today"
    @Environment(\.scenePhase) private var phase
    @AppStorage("equip.selected") private var equipment = ""
    @AppStorage("units.weight") private var weightUnit = WeightUnit.lb.rawValue

    var body: some View {
        // iPhone: tab bar. iPad: the same four places in a sidebar (the prototype's iPad layout).
        withTokens { tk in
        TabView(selection: $tab) {
            Tab("Today", systemImage: "sun.max", value: "today") { TodayView(history: history, customs: customs) { tab = "progress" } }
            Tab("Calendar", systemImage: "calendar", value: "calendar") { CalendarView(history: history, customs: customs) }
            Tab("Progress", systemImage: "chart.bar", value: "progress") { ProgressTab(customs: customs, history: history) }
            Tab("More", systemImage: "ellipsis", value: "more") { MoreView(customs: customs, history: history) }
        }
        .tabViewStyle(.sidebarAdaptable)
        .tabBarMinimizeBehavior(.onScrollDown)
        .tint(tk.accent)
        .task { ListeningMeter.shared.start(); Downloads.shared.fetch() }
        #if DEBUG
        // scripts/screenshots.sh opens a page by launch argument. Not in release builds.
        .onAppear { if let t = UserDefaults.standard.string(forKey: "shot.tab") { tab = t } }
        .sheet(isPresented: .constant(UserDefaults.standard.bool(forKey: "shot.books"))) {
            NavigationStack { AudiobooksView() }
        }
        .sheet(isPresented: .constant(UserDefaults.standard.string(forKey: "shot.music") != nil)) {
            NavigationStack {
                if let text = UserDefaults.standard.string(forKey: "shot.music"), text != "library" { FreeMusicView(text: text) }
                else { MusicLibraryView() }
            }
        }
        .sheet(isPresented: .constant(UserDefaults.standard.string(forKey: "shot.read") != nil)) {
            NavigationStack {
                if UserDefaults.standard.string(forKey: "shot.read") == "book" {
                    BookReaderView(book: ReadingBook(id: 11, title: "Alice's Adventures in Wonderland", author: "Lewis Carroll"))
                } else { ReadBooksView() }
            }
        }
        .sheet(isPresented: .constant(UserDefaults.standard.string(forKey: "shot.coach") != nil)) {
            let history = HistoryStore()
            NavigationStack {
                switch UserDefaults.standard.string(forKey: "shot.coach") {
                case "ready": ReadinessView()
                case "goal": GoalView(history: history)
                case "tests": TestsView()
                case "test": TestView(test: .oneRepMax)
                case "race": RacePlanView(history: history)
                case "method": CoachMethodView()
                case "awards": AwardsView(customs: customs, history: history)
                case "listening": ListeningView()
                case "radio": RadioView()
                case "data": DataView(history: history)
                case "strength": if let e = ActivityCatalog.entry(id: "str") { ActivityProgressView(entry: e, history: history) }
                default: CoachHub(history: history)
                }
            }
        }
        .sheet(isPresented: .constant(UserDefaults.standard.bool(forKey: "shot.apple"))) {
            NavigationStack { AppleMusicView() }
        }
        .sheet(isPresented: .constant(UserDefaults.standard.string(forKey: "shot.pods") != nil)) {
            NavigationStack { PodcastsView(text: UserDefaults.standard.string(forKey: "shot.pods") ?? "") }
        }
        .sheet(isPresented: .constant(UserDefaults.standard.string(forKey: "shot.show") != nil)) {
            if let feed = UserDefaults.standard.string(forKey: "shot.show").flatMap(URL.init(string:)) {
                NavigationStack { PodcastShowView(show: PodcastShow(feed: feed, title: "", author: "", artwork: nil)) }
            }
        }
        .sheet(isPresented: .constant(UserDefaults.standard.string(forKey: "shot.book") != nil)) {
            if let id = UserDefaults.standard.string(forKey: "shot.book") {
                NavigationStack { BookView(book: Audiobook(id: id, title: "The Art of War", author: "Sun Tzu")) }
            }
        }
        .sheet(isPresented: .constant(UserDefaults.standard.string(forKey: "shot.exercise") != nil)) {
            if let id = UserDefaults.standard.string(forKey: "shot.exercise"), let e = StrengthToday.library?.exercise(id: id) {
                NavigationStack { ExerciseDetailView(exercise: e) }
            }
        }
        #endif
        .task { PlanSync.shared.attach(history) }
        // The Watch's strength exercises: renewed when the app opens, after a session
        // (it holds the last weights) and when the equipment changes.
        .task(id: "\(phase == .active)\(equipment)\(history.records.count)") {
            if phase == .active { await StrengthToday.sendToWatch(history: history) }
        }
        .onChange(of: weightUnit) { PlanSync.shared.sendSettings() }
        // Siri and Shortcuts: start the activity that was asked for.
        .fullScreenCover(item: Binding(get: { request.plan }, set: { if $0 == nil { request.activityID = nil } })) { plan in
            RunDestination(plan: plan, history: history, skipSetup: true)
        }
        }
    }
}

struct PlaceholderView: View {
    let title: String
    let symbol: String

    var body: some View {
        ContentUnavailableView(title, systemImage: symbol, description: Text("Coming in a later build."))
    }
}
