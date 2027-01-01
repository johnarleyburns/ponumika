import Foundation
import Testing
@testable import PonumikaCore

@Suite struct ActivityStatsTests {
    private var utc: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC") ?? .gmt
        return c
    }

    private func record(_ id: String, daysAgo: Double, minutes: Int, activity: String = "walk") -> RunRecord {
        RunRecord(id: id, activityID: activity, startedAt: now.addingTimeInterval(-daysAgo * 86_400),
                  seconds: minutes * 60, completed: true)
    }

    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    @Test func timesReadLikeThePrototype() {
        #expect(DurationText.short(seconds: 0) == "0")
        #expect(DurationText.short(seconds: 70) == "1 min")
        #expect(DurationText.short(seconds: 32 * 60) == "32 min")
        #expect(DurationText.short(seconds: 93 * 60) == "1.6 h")
        #expect(DurationText.short(seconds: 120 * 60) == "2 h")
    }

    @Test func theWeekIsSevenDaysEndingToday() {
        let stats = ActivityStats(records: [record("a", daysAgo: 0, minutes: 10), record("b", daysAgo: 6, minutes: 20),
                                            record("c", daysAgo: 7, minutes: 40), record("d", daysAgo: 0, minutes: 5, activity: "yoga")],
                                  activityID: "walk", now: now, calendar: utc)
        #expect(stats.days.count == 7)
        #expect(stats.days.first?.seconds == 1200)
        #expect(stats.days.last?.seconds == 600)
        #expect(stats.weekSeconds == 1800)
        #expect(stats.totalSeconds == 4200)
        #expect(stats.sessions.map(\.id) == ["a", "b", "c"])
    }

    @Test func onlyExerciseCountsTowardTheWeek() throws {
        let today = try #require(ISODay(date: now, calendar: utc))
        let summary = HistorySummary(records: [record("a", daysAgo: 1, minutes: 30), record("b", daysAgo: 1, minutes: 50, activity: "read"),
                                               record("c", daysAgo: 9, minutes: 30)], calendar: utc)
        #expect(summary.weekExerciseMinutes(today: today) { ActivityCatalog.entry(id: $0)?.group } == 30)
    }
}
