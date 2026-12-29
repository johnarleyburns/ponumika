import Testing
@testable import PonumikaCore

@Suite struct ReminderPlanTests {
    private let today = ISODay("2026-12-28")!   // Monday

    private func daily(_ id: String, _ time: String, title: String = "") -> CalendarEvent {
        CalendarEvent(id: id, activityID: "yoga", title: title, time: time, minutes: 30, repeatRule: .daily)
    }

    @Test func passedTimesTodayAreLeftOut() {
        let r = ReminderPlan.upcoming(events: [daily("a", "06:00"), daily("b", "18:00")],
                                      today: today, nowMinute: 12 * 60, horizonDays: 0)
        #expect(r.map(\.eventID) == ["b"])
        let exact = ReminderPlan.upcoming(events: [daily("a", "12:00")], today: today, nowMinute: 12 * 60, horizonDays: 0)
        #expect(exact.isEmpty)
    }

    @Test func orderedByDayThenTime() {
        let r = ReminderPlan.upcoming(events: [daily("late", "20:00"), daily("early", "07:00")],
                                      today: today, nowMinute: 0, horizonDays: 1)
        #expect(r.map(\.id) == ["early|2026-12-28", "late|2026-12-28", "early|2026-12-29", "late|2026-12-29"])
    }

    @Test func limitCapsTheCountAndKeepsTheEarliest() {
        let r = ReminderPlan.upcoming(events: [daily("a", "07:00")], today: today, nowMinute: 0, limit: 3)
        #expect(r.map(\.day.description) == ["2026-12-28", "2026-12-29", "2026-12-30"])
        #expect(ReminderPlan.upcoming(events: [daily("a", "07:00")], today: today, nowMinute: 0, limit: 0).isEmpty)
    }

    @Test func titleFallsBackToTheActivityName() {
        let r = ReminderPlan.upcoming(events: [daily("a", "07:00"), daily("b", "08:00", title: "Morning flow")],
                                      today: today, nowMinute: 0, horizonDays: 0)
        #expect(r.map(\.title) == ["Yoga", "Morning flow"])
    }

    @Test func unreadableTimesAndSkippedDaysAreLeftOut() {
        var skipped = daily("s", "09:00")
        skipped.skipped = [today]
        let r = ReminderPlan.upcoming(events: [daily("bad", "9am"), skipped], today: today, nowMinute: 0, horizonDays: 1)
        #expect(r.map(\.id) == ["s|2026-12-29"])
    }

    @Test func theWorkingDefaultStaysUnderTheSystemLimit() {
        #expect(ReminderPlan.defaultLimit < 64)
    }
}
