import SwiftUI
import PonumikaCore

@main
struct PonumikaWatchApp: App {
    @State private var history = HistoryStore()

    var body: some Scene {
        WindowGroup {
            WatchRoot(history: history)
        }
    }
}

/// The Watch app: home, then a run. Rules (docs/DESIGN_SYSTEM.md): no touchable
/// buttons in the top toolbar, Back sits at the end of the scroll content, and
/// the one floating control is a large green check at the bottom.
struct WatchRoot: View {
    let history: HistoryStore
    @State private var running: RunPlan?

    var body: some View {
        NavigationStack {
            WatchHome { running = $0 }
                .navigationDestination(item: $running) { plan in
                    if plan.entry.id == "str" {
                        WatchStrengthView(plan: nil, runPlan: plan, history: history)
                    } else {
                        WatchRunView(plan: plan, history: history)
                    }
                }
        }
    }
}

/// Greeting, one suggestion with Start, then every activity as a plain row in
/// the fixed order. No images in lists on the Watch.
struct WatchHome: View {
    let start: (RunPlan) -> Void
    @State private var selectedID = "str"

    var body: some View {
        withTokens { tk in
            ScrollView {
                VStack(alignment: .leading, spacing: Space.s2) {
                    Text(Greeting.text(hour: Calendar.current.component(.hour, from: Date())))
                        .font(tk.title)
                    if let entry = ActivityCatalog.entry(id: selectedID) {
                        StickFigureView(pose: .pose(for: entry.figure))
                            .frame(height: 64)
                            .frame(maxWidth: .infinity)
                        Button { start(RunPlan(entry: entry)) } label: {
                            Text("Start \(entry.name)")
                                .font(tk.bodyStrong)
                                .frame(maxWidth: .infinity, minHeight: tk.ctaHeight)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.green)
                    }
                    ForEach(ActivityCatalog.groups) { section in
                        Text(section.group.title.uppercased())
                            .font(tk.captionStrong)
                            .foregroundStyle(.secondary)
                            .padding(.top, Space.s2)
                        ForEach(section.entries) { entry in
                            Button(entry.name) { selectedID = entry.id }
                                .font(tk.body)
                                .frame(maxWidth: .infinity, minHeight: tk.compactHeight, alignment: .leading)
                        }
                    }
                }
                .padding(.horizontal, Space.s2)
            }
        }
    }
}
