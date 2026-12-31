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
    @State private var sync = PlanSync.shared

    var body: some View {
        NavigationStack {
            WatchHome(history: history, sync: sync) { running = $0 }
                .navigationDestination(item: $running) { plan in
                    if plan.entry.id == "str" {
                        WatchStrengthView(plan: nil, runPlan: plan, history: history)
                    } else if plan.entry.id == "box" {
                        WatchBoxingView(plan: plan, history: history)
                    } else if plan.entry.id == "yoga" {
                        WatchYogaView(plan: plan, history: history)
                    } else if plan.entry.canGoOutdoors {
                        WatchOutdoorFlow(plan: plan, history: history)
                    } else {
                        WatchRunView(plan: plan, history: history)
                    }
                }
        }
        .task {
            OutdoorRecorder.recover(into: history)
            sync.attach(history)
        }
        .onChange(of: history.records.count) { sync.sendFinished() }
    }
}

/// The time and one suggestion with Start (as in the prototype's Watch home), then
/// every activity as a plain row in the fixed order. Tapping a row starts it.
struct WatchHome: View {
    let history: HistoryStore
    let sync: PlanSync
    let start: (RunPlan) -> Void

    var body: some View {
        withTokens { tk in
            let now = Date()
            let pick = SuggestionEngine.ranked(now: now, history: history.records).first
            ScrollView {
                VStack(alignment: .leading, spacing: Space.s2) {
                    Text(now, format: .dateTime.hour().minute())
                        .font(tk.title)
                        .accessibilityAddTraits(.isHeader)
                    if let pick, let entry = ActivityCatalog.entry(id: pick.activityID) {
                        VStack(alignment: .leading, spacing: Space.s1) {
                            Text("SUGGESTED").font(tk.captionStrong).foregroundStyle(tk.onGradientSecondary)
                            ActivityFigure(id: entry.figureID)
                                .frame(height: 64)
                                .frame(maxWidth: .infinity)
                            Text(pick.title).font(tk.bodyStrong).foregroundStyle(tk.onGradient)
                            PrimaryButton(title: "Start", label: "Start \(pick.title)", tokens: tk) {
                                start(RunPlan(entry: entry, minutes: pick.minutes))
                            }
                        }
                        .padding(Space.s2)
                        .background(tk.gradient(for: entry),
                                    in: RoundedRectangle(cornerRadius: tk.cardRadius, style: .continuous))
                    }
                    NavigationLink {
                        WatchCalendarView(sync: sync, start: start)
                    } label: {
                        Text("Calendar").font(tk.body)
                            .frame(maxWidth: .infinity, minHeight: tk.tapTarget, alignment: .leading)
                    }
                    ForEach(ActivityCatalog.groups) { section in
                        Text(section.group.title.uppercased())
                            .font(tk.captionStrong)
                            .foregroundStyle(.secondary)
                            .padding(.top, Space.s2)
                            .accessibilityAddTraits(.isHeader)
                        ForEach(section.entries) { entry in
                            Button(entry.name) { start(RunPlan(entry: entry)) }
                                .font(tk.body)
                                .frame(maxWidth: .infinity, minHeight: tk.tapTarget, alignment: .leading)
                        }
                    }
                }
                .padding(.horizontal, Space.s2)
            }
        }
    }
}
