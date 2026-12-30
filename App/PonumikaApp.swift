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
        TabView {
            TodayView(history: history, customs: customs)
                .tabItem { Label("Today", systemImage: "sun.max") }
            CalendarView(history: history, customs: customs)
                .tabItem { Label("Calendar", systemImage: "calendar") }
            ProgressTab(customs: customs, history: history)
                .tabItem { Label("Progress", systemImage: "chart.bar") }
            MoreView(customs: customs, history: history)
                .tabItem { Label("More", systemImage: "ellipsis") }
        }
        .tabBarMinimizeBehavior(.onScrollDown)
    }
}

struct PlaceholderView: View {
    let title: String
    let symbol: String

    var body: some View {
        ContentUnavailableView(title, systemImage: symbol, description: Text("Coming in a later build."))
    }
}
