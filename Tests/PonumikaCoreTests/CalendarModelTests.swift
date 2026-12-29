import Testing
@testable import PonumikaCore

@Suite struct CalendarModelTests {
    private func day(_ s: String) -> ISODay { ISODay(s)! }

    @Test func parsingIsStrict() {
        #expect(ISODay("2026-12-28") != nil)
        #expect(ISODay("2026-2-28") == nil)
        #expect(ISODay("2026-02-30") == nil)
        #expect(ISODay("2025-02-29") == nil)
        #expect(ISODay("2024-02-29") != nil)
        #expect(ISODay("2026-13-01") == nil)
        #expect(ISODay("garbage") == nil)
        #expect(day("2026-01-05").description == "2026-01-05")
    }

    @Test func weekdaysMatchTheRealCalendar() {
        #expect(day("2026-12-28").weekday == 1)   // Monday
        #expect(day("2026-12-27").weekday == 0)   // Sunday
        #expect(day("2000-01-01").weekday == 6)   // Saturday
        #expect(day("2024-02-29").weekday == 4)   // Thursday
    }

    @Test func addingDaysCrossesMonthsAndYears() {
        #expect(day("2026-12-31").adding(days: 1) == day("2027-01-01"))
        #expect(day("2027-01-01").adding(days: -1) == day("2026-12-31"))
        #expect(day("2024-02-28").adding(days: 2) == day("2024-03-01"))
        #expect(day("2026-12-28").adding(days: 0) == day("2026-12-28"))
        #expect(day("2026-01-31").adding(days: 400) == day("2027-03-07"))
    }

    @Test func orderingIsChronological() {
        #expect(day("2026-01-31") < day("2026-02-01"))
        #expect(day("2025-12-31") < day("2026-01-01"))
        #expect(!(day("2026-05-05") < day("2026-05-05")))
    }

    private func event(_ id: String, _ rule: Repeat, time: String = "18:00", date: String? = nil,
                       weekdays: [Int] = [], from: String? = nil, skipped: [String] = []) -> CalendarEvent {
        CalendarEvent(id: id, activityID: "yoga", time: time, minutes: 45, repeatRule: rule,
                      date: date.map(day), weekdays: weekdays, from: from.map(day), skipped: skipped.map(day))
    }

    @Test func onceHappensOnlyOnItsDay() {
        let e = event("a", .once, date: "2026-12-30")
        #expect(e.occurs(on: day("2026-12-30")))
        #expect(!e.occurs(on: day("2026-12-31")))
    }

    @Test func dailyStartsAtFrom() {
        let e = event("a", .daily, from: "2026-12-29")
        #expect(!e.occurs(on: day("2026-12-28")))
        #expect(e.occurs(on: day("2026-12-29")))
        #expect(e.occurs(on: day("2030-01-01")))
        #expect(event("b", .daily).occurs(on: day("1999-01-01")))
    }

    @Test func weeklyUsesChosenWeekdays() {
        let e = event("a", .weekly, weekdays: [1, 3])   // Mon, Wed
        #expect(e.occurs(on: day("2026-12-28")))
        #expect(!e.occurs(on: day("2026-12-29")))
        #expect(e.occurs(on: day("2026-12-30")))
        #expect(!event("b", .weekly, weekdays: []).occurs(on: day("2026-12-28")))
        #expect(!event("c", .weekly, weekdays: [1], from: "2027-01-04").occurs(on: day("2026-12-28")))
    }

    @Test func skippedDaysAreSkipped() {
        let e = event("a", .daily, skipped: ["2026-12-28"])
        #expect(!e.occurs(on: day("2026-12-28")))
        #expect(e.occurs(on: day("2026-12-29")))
    }

    @Test func dayListIsSortedByTimeAndStable() {
        let all = [event("late", .daily, time: "19:30"), event("early", .daily, time: "06:15"),
                   event("tie1", .daily, time: "08:00"), event("tie2", .daily, time: "08:00"),
                   event("bad", .daily, time: "8am"), event("other", .once, date: "2026-12-30")]
        let ids = CalendarPlan.events(on: day("2026-12-28"), in: all).map(\.id)
        #expect(ids == ["early", "tie1", "tie2", "late", "bad"])
    }

    @Test func minuteOfDay() {
        #expect(event("a", .once, time: "00:00").minuteOfDay == 0)
        #expect(event("a", .once, time: "23:59").minuteOfDay == 1439)
        #expect(event("a", .once, time: "24:00").minuteOfDay == nil)
        #expect(event("a", .once, time: "7:00").minuteOfDay == nil)
    }

    @Test func busyDaysForAMonth() {
        let all = [event("a", .once, date: "2026-12-05"), event("b", .weekly, weekdays: [0])]
        let busy = CalendarPlan.busyDays(year: 2026, month: 12, in: all)
        #expect(busy == [5, 6, 13, 20, 27])
        #expect(CalendarPlan.busyDays(year: 2026, month: 13, in: all).isEmpty)
    }

    @Test func removingOneDayKeepsTheSeriesAndDeletesAOneOff() {
        let series = event("s", .weekly, weekdays: [1])
        let once = event("o", .once, date: "2026-12-28")
        let after = CalendarPlan.removing(day: day("2026-12-28"), eventID: "s", from: [series, once])
        #expect(after.count == 2)
        #expect(!after[0].occurs(on: day("2026-12-28")))
        #expect(after[0].occurs(on: day("2027-01-04")))
        let gone = CalendarPlan.removing(day: day("2026-12-28"), eventID: "o", from: after)
        #expect(gone.map(\.id) == ["s"])
        // Removing the same day twice does not duplicate the skip.
        let twice = CalendarPlan.removing(day: day("2026-12-28"), eventID: "s", from: after)
        #expect(twice[0].skipped.count == 1)
    }
}
