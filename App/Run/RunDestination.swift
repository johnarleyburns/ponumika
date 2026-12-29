import SwiftUI
import PonumikaCore

/// Where Start leads: strength has its own planner and set screens; every other
/// activity uses the shared run screen.
struct RunDestination: View {
    let plan: RunPlan
    let history: HistoryStore

    var body: some View {
        if plan.entry.id == "str" {
            StrengthFlowView(plan: plan, history: history)
        } else {
            RunView(plan: plan, history: history)
        }
    }
}
