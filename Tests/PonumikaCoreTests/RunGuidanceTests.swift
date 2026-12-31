import Testing
@testable import PonumikaCore

@Suite struct RunGuidanceTests {
    private func plan(_ id: String, minutes: Int? = nil, openEnded: Bool = false) -> RunPlan {
        RunPlan(entry: ActivityCatalog.entry(id: id)!, minutes: minutes, openEnded: openEnded)
    }

    @Test func fullStyleKeepsEveryTip() {
        let p = plan("run")
        let g = RunGuidance(plan: p, style: .full, meditation: MeditationSettings())
        #expect(g.schedule.tips == p.schedule.tips)
    }

    @Test func safetyOnlyKeepsOnlySafetyCues() {
        let g = RunGuidance(plan: plan("cook"), style: .safety, meditation: MeditationSettings())
        #expect(!g.schedule.tips.isEmpty)
        #expect(g.schedule.tips.allSatisfy { $0.kind == "safety" })
    }

    @Test func lightDropsEverySecondNonSafetyCue() {
        let all = plan("study").schedule.tips
        let g = RunGuidance(plan: plan("study"), style: .light, meditation: MeditationSettings())
        #expect(g.schedule.tips.count < all.count)
        #expect(g.schedule.tips.first == all.first)
    }

    @Test func guidedMeditationHasPromptsAndClosing() {
        let g = RunGuidance(plan: plan("med", minutes: 10), style: .full, meditation: MeditationSettings(guided: true))
        #expect(g.schedule.tips.count == 7)
        #expect(g.schedule.tips.last?.tip.text.contains("open your eyes") == true)
        // The breath prompt carries a source; the others make no claim.
        #expect(g.schedule.tips.filter { $0.tip.source != nil }.count == 1)
    }

    @Test func silentMeditationHasBellsOnly() {
        let g = RunGuidance(plan: plan("med", minutes: 10), style: .full, meditation: MeditationSettings(guided: false))
        #expect(g.schedule.tips.isEmpty)
        #expect(g.bells == [596])
    }

    @Test func intervalBellsStopBeforeTheEnd() {
        let g = RunGuidance(plan: plan("med", minutes: 10), style: .full,
                            meditation: MeditationSettings(guided: false, intervalMinutes: 2))
        #expect(g.bells == [120, 240, 360, 480, 596])
        #expect(g.bellsRung(by: 250) == 2)
    }

    @Test func shortMeditationHasNoClosingPrompt() {
        let g = RunGuidance(plan: plan("med", minutes: 2), style: .full, meditation: MeditationSettings())
        #expect(g.schedule.tips.count == 6)
    }

    @Test func openEndedMeditationRingsIntervalsOnly() {
        let g = RunGuidance(plan: plan("med", openEnded: true), style: .full,
                            meditation: MeditationSettings(guided: true, intervalMinutes: 10))
        #expect(g.bells.first == 600)
        #expect(g.bells.last == 6600)
        #expect(g.schedule.tips.isEmpty)
    }
}
