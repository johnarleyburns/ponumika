import SwiftUI
import PonumikaCore

/// Where Start leads: strength, boxing and yoga have their own screens; every other
/// activity uses the shared run screen.
struct RunDestination: View {
    let plan: RunPlan
    let history: HistoryStore
    /// A scheduled event already carries its length, so it skips the setup screen.
    var skipSetup = false
    /// A length suggested on Today; the setup screen starts on it when it is offered.
    var preferredMinutes: Int?
    /// Set once a length has been chosen on the setup screen.
    @State private var chosen: RunPlan?

    var body: some View {
        if plan.entry.id == "str" {
            StrengthFlowView(plan: plan, history: history, skipSetup: skipSetup)
        } else if plan.entry.id == "box" {
            BoxingFlowView(plan: plan, history: history, skipSetup: skipSetup)
        } else if plan.entry.id == "yoga" {
            YogaFlowView(plan: plan, history: history, skipSetup: skipSetup)
        } else if skipSetup || RunSetup.choices(for: plan.entry.id).isEmpty {
            RunView(plan: plan, history: history)
        } else if let chosen {
            RunView(plan: chosen, history: history)
        } else {
            SetupView(entry: plan.entry, preferredMinutes: preferredMinutes) { chosen = RunPlan(entry: plan.entry, choice: $0) }
        }
    }
}
