import Foundation
import Testing
@testable import PonumikaCore

@Suite struct RunHistoryTests {
    private var utc: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        return c
    }
    private func date(_ iso: String, hour: Int = 12) -> Date {
        let d = ISODay(iso)!
        return utc.date(from: DateComponents(year: d.year, month: d.month, day: d.day, hour: hour))!
    }
    private func rec(_ id: String, _ iso: String, minutes: Int, activity: String = "run") -> RunRecord {
        RunRecord(id: id, activityID: activity, startedAt: date(iso), seconds: minutes * 60, completed: true)
    }
    private func summary(_ r: [RunRecord]) -> HistorySummary { HistorySummary(records: r, calendar: utc) }
    private let today = ISODay("2026-12-28")!

    @Test func tooShortRunsAreNotKept() {
        let t0 = date("2026-12-28")
        var s = RunSession(activityID: "walk", duration: .indefinite, startedAt: t0)
        #expect(RunRecord.make(from: s, now: t0.addingTimeInterval(59), id: "a") == nil)
        let kept = RunRecord.make(from: s, now: t0.addingTimeInterval(60), id: "a")
        #expect(kept?.seconds == 60)
        #expect(kept?.completed == false)
        s.pause(at: t0.addingTimeInterval(120))
        #expect(RunRecord.make(from: s, now: t0.addingTimeInterval(9999), id: "b")?.seconds == 120)
    }

    @Test func aFullFixedRunIsCompleted() {
        let t0 = date("2026-12-28")
        let s = RunSession(activityID: "med", duration: .fixed(seconds: 600), startedAt: t0)
        let r = RunRecord.make(from: s, now: t0.addingTimeInterval(700), id: "m")
        #expect(r?.seconds == 600)
        #expect(r?.completed == true)
    }

    @Test func weekMinutesCoverSevenDaysEndingToday() {
        let s = summary([rec("a", "2026-12-28", minutes: 30), rec("b", "2026-12-22", minutes: 20),
                         rec("c", "2026-12-21", minutes: 99), rec("d", "2026-12-29", minutes: 99)])
        #expect(s.weekMinutes(today: today) == 50)
    }

    @Test func streakCountsConsecutiveDays() {
        let s = summary([rec("a", "2026-12-28", minutes: 5), rec("b", "2026-12-27", minutes: 5),
                         rec("c", "2026-12-27", minutes: 5), rec("d", "2026-12-25", minutes: 5)])
        #expect(s.streak(today: today) == 2)
    }

    @Test func aStreakSurvivesATodayWithNoRunYet() {
        let s = summary([rec("b", "2026-12-27", minutes: 5), rec("c", "2026-12-26", minutes: 5)])
        #expect(s.streak(today: today) == 2)
        #expect(summary([rec("x", "2026-12-20", minutes: 5)]).streak(today: today) == 0)
        #expect(summary([]).streak(today: today) == 0)
    }

    @Test func totalsAndOrder() {
        let s = summary([rec("a", "2026-12-20", minutes: 10, activity: "yoga"), rec("b", "2026-12-28", minutes: 5),
                         rec("c", "2026-12-21", minutes: 7, activity: "yoga")])
        #expect(s.totalSeconds(activityID: "yoga") == 17 * 60)
        #expect(s.recent.map(\.id) == ["b", "c", "a"])
    }

    @Test func storageRoundTripAndKeepsAnUnreadableFile() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("hist-\(UUID().uuidString).json")
        let store = HistoryStorage(url: url)
        #expect(store.load() == .records([]))
        let r = rec("a", "2026-12-28", minutes: 12)
        try store.save([r])
        #expect(store.load() == .records([r]))
        try Data("oops".utf8).write(to: url)
        guard case .recovered(let backup) = store.load() else { Issue.record("expected recovery"); return }
        #expect(try Data(contentsOf: backup) == Data("oops".utf8))
    }
}
