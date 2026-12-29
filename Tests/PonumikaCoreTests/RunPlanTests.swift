import Foundation
import Testing
@testable import PonumikaCore

@Suite struct RunPlanTests {
    private func plan(_ id: String, minutes: Int? = nil) -> RunPlan {
        RunPlan(entry: ActivityCatalog.entry(id: id)!, minutes: minutes)
    }

    @Test func defaultLengths() {
        #expect(plan("walk").duration == .fixed(seconds: 1800))
        #expect(plan("med").duration == .fixed(seconds: 600))
        #expect(plan("walk", minutes: 45).duration == .fixed(seconds: 2700))
    }

    @Test func strengthEndsWhenTheSetsAreDone() {
        #expect(plan("str").duration == .indefinite)
    }

    @Test func drivingHasNoEnd() {
        #expect(plan("drive").duration == .indefinite)
        #expect(plan("drive", minutes: 10).duration == .indefinite)
    }

    @Test func theScheduleCarriesTheActivitysTips() {
        let p = plan("dance")
        #expect(p.schedule.tips.count == 4)
        #expect(p.schedule.current(elapsed: 0) != nil)
    }

    @Test func aNewSessionStartsRunningAtZero() {
        let now = Date(timeIntervalSince1970: 5)
        let s = plan("walk").newSession(at: now)
        #expect(s.state == .running)
        #expect(s.activityID == "walk")
        #expect(s.elapsed(at: now) == 0)
    }

    @Test func plansCanBeHeldInASet() {
        #expect(Set([plan("walk"), plan("walk"), plan("run")]).count == 2)
    }

    @Test func clockText() {
        #expect(ClockText.text(seconds: 0) == "0:00")
        #expect(ClockText.text(seconds: 65) == "1:05")
        #expect(ClockText.text(seconds: 1800) == "30:00")
        #expect(ClockText.text(seconds: 3600) == "1:00:00")
        #expect(ClockText.text(seconds: 3725) == "1:02:05")
        #expect(ClockText.text(seconds: -4) == "0:00")
    }
}
