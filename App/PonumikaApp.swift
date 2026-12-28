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
    var body: some View {
        TabView {
            TodayView()
                .tabItem { Label("Today", systemImage: "sun.max") }
            PlaceholderView(title: "Calendar", symbol: "calendar")
                .tabItem { Label("Calendar", systemImage: "calendar") }
            PlaceholderView(title: "Progress", symbol: "chart.bar")
                .tabItem { Label("Progress", systemImage: "chart.bar") }
            PlaceholderView(title: "More", symbol: "ellipsis")
                .tabItem { Label("More", systemImage: "ellipsis") }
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
