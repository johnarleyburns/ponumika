import SwiftUI
import PonumikaCore

@main
struct PonumikaApp: App {
    var body: some Scene {
        WindowGroup {
            RootTabs()
        }
    }
}

/// The phone's tabs. Watch and iPad are not tabs in the app (they are mockups
/// in the web prototype). Calendar, Progress and More arrive in later milestones.
struct RootTabs: View {
    @State private var history = HistoryStore()
    @State private var customs = CustomActivityStore()
    @State private var request = LaunchRequest.shared
    @State private var tab = "today"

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
        // iPad opens with the sidebar, as in the prototype; iPhone keeps its tab bar.
        .defaultAdaptableTabBarPlacement(.sidebar)
        .tabBarMinimizeBehavior(.onScrollDown)
        .tint(tk.accent)
        #if DEBUG
        // scripts/screenshots.sh opens a page by launch argument. Not in release builds.
        .onAppear { if let t = UserDefaults.standard.string(forKey: "shot.tab") { tab = t } }
        #endif
        .task { PlanSync.shared.attach(history) }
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
