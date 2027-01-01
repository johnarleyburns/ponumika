import SwiftUI
import PonumikaCore

@main
struct PonumikaWatchApp: App {
    @WKApplicationDelegateAdaptor(WatchDelegate.self) private var delegate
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
    @State private var page = 0
    @State private var planning: WatchPlanPage?

    var body: some View {
        NavigationStack {
            WatchHome(history: history, sync: sync, page: $page, open: { planning = $0 }) { running = $0 }
                .navigationDestination(item: $planning) { first in
                    WatchPlanDestination(page: first, history: history, sync: sync,
                                         start: startPlanned,
                                         home: { planning = nil; if let p = $0 { page = p } })
                }
                .navigationDestination(item: $running) { plan in
                    if plan.entry.id == "str" {
                        WatchStrengthView(plan: sync.strength?.plan(for: StrengthPlans.day(of: Date())), runPlan: plan, history: history)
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
        #if DEBUG
        // scripts/screenshots.sh opens a page or a run by launch argument. Not in release builds.
        .onAppear {
            let d = UserDefaults.standard
            page = d.integer(forKey: "shot.page")
            if let p = d.string(forKey: "shot.plan") { planning = WatchPlanPage.shot(p, sync) }
            if let id = d.string(forKey: "shot.run"), running == nil, let e = ActivityCatalog.entry(id: id) { running = RunPlan(entry: e) }
        }
        #endif
        .task {
            OutdoorRecorder.recover(into: history)
            sync.attach(history)
        }
        .onChange(of: history.records.count) { sync.sendFinished() }
        .fullScreenCover(isPresented: Binding(get: { WatchWorkout.shared.isForPhone },
                                              set: { if !$0 { WatchWorkout.shared.stopForPhone() } })) {
            WatchPhoneHeartView()
        }
    }

    /// Leaves the planning pages first, then starts: two page changes at once get lost.
    private func startPlanned(_ plan: RunPlan) {
        planning = nil
        Task {
            try? await Task.sleep(for: .milliseconds(400))
            running = plan
        }
    }
}
