import SwiftUI
import PonumikaCore

@main
struct PonumikaWatchApp: App {
    var body: some Scene {
        WindowGroup {
            WatchHome()
        }
    }
}

/// Watch home face: the greeting and one suggestion. Pager, calendar and the
/// run pages arrive with the Watch milestone.
struct WatchHome: View {
    private let tokens = DesignTokens.tokens(for: .watch)

    var body: some View {
        let hour = Calendar.current.component(.hour, from: Date())
        let entry = ActivityCatalog.entry(id: "str")
        VStack(spacing: Space.s2) {
            Text(Greeting.text(hour: hour))
                .font(.system(size: tokens.title, weight: .bold))
            if let entry {
                StickFigureView(pose: .pose(for: entry.figure))
                    .frame(height: 70)
                Button(entry.name) {
                    // Watch milestone: start the run.
                }
                .font(.system(size: tokens.body, weight: .semibold))
                .frame(height: tokens.ctaHeight)
            }
        }
        .padding(.horizontal, Space.s2)
    }
}
