import SwiftUI
import PonumikaCore

/// Where Start leads: strength, boxing and yoga have their own screens; every other
/// activity uses the shared run screen.
struct RunDestination: View {
    let plan: RunPlan
    let history: HistoryStore

    var body: some View {
        if plan.entry.id == "str" {
            StrengthFlowView(plan: plan, history: history)
        } else if plan.entry.id == "box" {
            BoxingFlowView(plan: plan, history: history)
        } else if plan.entry.id == "yoga" {
            YogaFlowView(plan: plan, history: history)
        } else {
            RunView(plan: plan, history: history)
        }
    }
}
