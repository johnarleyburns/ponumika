import Foundation
import Testing
@testable import PonumikaCore

@Suite struct WidgetSnapshotTests {
    private var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "America/Chicago")!
        return c
    }
    private func date(_ y: Int, _ m: Int, _ d: Int, _ h: Int, _ min: Int) -> Date {
        cal.date(from: DateComponents(year: y, month: m, day: d, hour: h, minute: min))!
    }
    private func run(_ id: String, _ when: Date, minutes: Int) -> RunRecord {
        RunRecord(id: id, activityID: "walk", startedAt: when, seconds: minutes * 60, completed: true)
    }

    @Test func emptyHasNothingToShow() {
        let s = WidgetSnapshot.empty(now: date(2026, 12, 29, 9, 0))
        #expect(s.weekMinutes == 0 && s.streak == 0 && s.nextStart == nil && s.nextTitle == nil)
    }

    @Test func recordsGiveWeekMinutesAndStreak() {
        let now = date(2026, 12, 29, 9, 0)
        let records = [run("a", date(2026, 12, 29, 7, 0), minutes: 30),
                       run("b", date(2026, 12, 28, 7, 0), minutes: 20),
                       run("c", date(2026, 12, 10, 7, 0), minutes: 99)]
        let s = WidgetSnapshot.empty(now: now).updating(records: records, now: now, calendar: cal)
        #expect(s.weekMinutes == 50)
        #expect(s.streak == 2)
    }

    @Test func nextEventIsTheEarliestOneStillToCome() throws {
        let now = date(2026, 12, 29, 9, 0)
        let today = try #require(ISODay(year: 2026, month: 12, day: 29))
        let past = CalendarEvent(id: "p", activityID: "walk", title: "", time: "08:00", minutes: 30, repeatRule: .once, date: today)
        let soon = CalendarEvent(id: "s", activityID: "yoga", title: "Evening flow", time: "18:30", minutes: 20, repeatRule: .once, date: today)
        let s = WidgetSnapshot.empty(now: now).updating(events: [past, soon], now: now, calendar: cal)
        #expect(s.nextTitle == "Evening flow")
        #expect(s.nextActivityID == "yoga")
        #expect(s.nextStart == date(2026, 12, 29, 18, 30))
    }

    @Test func noEventsClearsTheNextFields() {
        let now = date(2026, 12, 29, 9, 0)
        var s = WidgetSnapshot(generatedAt: now, nextTitle: "Old", nextActivityID: "walk", nextStart: now)
        s = s.updating(events: [], now: now, calendar: cal)
        #expect(s.nextTitle == nil && s.nextActivityID == nil && s.nextStart == nil)
    }

    @Test func updatingOneHalfKeepsTheOther() {
        let now = date(2026, 12, 29, 9, 0)
        let s = WidgetSnapshot(generatedAt: now, weekMinutes: 70, streak: 3)
            .updating(events: [], now: now, calendar: cal)
        #expect(s.weekMinutes == 70 && s.streak == 3)
    }

    @Test func roundTripsThroughJSON() throws {
        let now = date(2026, 12, 29, 9, 0)
        let s = WidgetSnapshot(generatedAt: now, weekMinutes: 5, streak: 1, nextTitle: "Walk", nextActivityID: "walk", nextStart: now)
        #expect(WidgetSnapshot.decode(try s.encoded()) == s)
        #expect(WidgetSnapshot.decode(Data("not json".utf8)) == nil)
    }
}
