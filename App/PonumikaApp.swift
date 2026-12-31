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

    var body: some View {
        // iPhone: tab bar. iPad: the same four places in a sidebar (the prototype's iPad layout).
        TabView {
            Tab("Today", systemImage: "sun.max") { TodayView(history: history, customs: customs) }
            Tab("Calendar", systemImage: "calendar") { CalendarView(history: history, customs: customs) }
            Tab("Progress", systemImage: "chart.bar") { ProgressTab(customs: customs, history: history) }
            Tab("More", systemImage: "ellipsis") { MoreView(customs: customs, history: history) }
        }
        .tabViewStyle(.sidebarAdaptable)
        .tabBarMinimizeBehavior(.onScrollDown)
        .task { PlanSync.shared.attach(history) }
    }
}

struct PlaceholderView: View {
    let title: String
    let symbol: String

    var body: some View {
        ContentUnavailableView(title, systemImage: symbol, description: Text("Coming in a later build."))
    }
}
