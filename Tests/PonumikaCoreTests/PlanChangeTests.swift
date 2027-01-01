import Foundation
import Testing
@testable import PonumikaCore

@Suite struct PlanChangeTests {
    private let today = ISODay("2027-01-01")!  // Friday

    private func weekly(_ id: String = "a") -> CalendarEvent {
        CalendarEvent(id: id, activityID: "yoga", time: "18:00", minutes: 30, repeatRule: .weekly, weekdays: [1, 3],
                      from: today, note: "mat")
    }

    private func judo() -> CustomActivity {
        CustomActivity.make(id: "c_1", name: "Judo", category: .exercise, minutes: 60, openEnded: false, figureID: "box")!
    }

    @Test func aNewEventArrivesOnceEvenWhenSentTwice() {
        var book = PlanBook(events: [], activities: [])
        let c = PlanChange(kind: .saveEvent(before: nil, after: weekly()))
        book.apply(c)
        book.apply(c)
        #expect(book.events == [weekly()])
    }

    @Test func bothDevicesEditsAreKept() {
        let before = weekly()
        var onPhone = before
        onPhone.time = "07:00"
        var onWatch = before
        onWatch.minutes = 45
        var book = PlanBook(events: [onPhone], activities: [])
        book.apply(PlanChange(kind: .saveEvent(before: before, after: onWatch)))
        #expect(book.events[0].time == "07:00")
        #expect(book.events[0].minutes == 45)
        #expect(book.events[0].note == "mat")
        #expect(book.events[0].weekdays == [1, 3])
    }

    @Test func aSkippedDayOnEitherSideStays() {
        var onPhone = weekly()
        onPhone.skipped = [ISODay("2027-01-04")!]
        var book = PlanBook(events: [onPhone], activities: [])
        let skip = PlanChange(kind: .skipDay(eventID: "a", day: ISODay("2027-01-06")!))
        book.apply(skip)
        book.apply(skip)
        #expect(book.events[0].skipped == [ISODay("2027-01-04")!, ISODay("2027-01-06")!])
        #expect(book.events.count == 1)
    }

    @Test func deletingTouchesOnlyWhatWasAsked() {
        var book = PlanBook(events: [weekly("a"), weekly("b")], activities: [])
        book.apply(PlanChange(kind: .deleteEvent(id: "a")))
        book.apply(PlanChange(kind: .deleteEvent(id: "unknown")))
        #expect(book.events.map(\.id) == ["b"])
    }

    @Test func deletingAnActivityTakesItsTimes() {
        var e = weekly()
        e.activityID = "c_1"
        var book = PlanBook(events: [e, weekly("b")], activities: [judo()])
        book.apply(PlanChange(kind: .deleteActivity(id: "c_1")))
        #expect(book.activities.isEmpty)
        #expect(book.events.map(\.id) == ["b"])
    }

    @Test func anActivityRenamedHereKeepsItsNewLengthFromThere() {
        var longer = judo()
        longer.minutes = 90
        var renamed = judo()
        renamed.name = "Judo club"
        var book = PlanBook(events: [], activities: [longer])
        book.apply(PlanChange(kind: .saveActivity(before: judo(), after: renamed)))
        #expect(book.activities[0].name == "Judo club")
        #expect(book.activities[0].minutes == 90)
    }

    @Test func theWatchShowsItsEditsUntilTheyAreConfirmed() throws {
        var queue = PlanQueue()
        let add = PlanChange(kind: .saveEvent(before: nil, after: weekly()))
        queue.add(add)
        let sent = PlanBook(events: [], activities: [])
        #expect(queue.book(over: sent).events.count == 1)
        let stored = try JSONDecoder().decode([PlanChange].self, from: JSONEncoder().encode(queue.waiting))
        #expect(stored == queue.waiting)
        queue.confirm([add.id, "other"])
        #expect(queue.waiting.isEmpty)
        #expect(queue.book(over: PlanBook(events: [weekly()], activities: [])).events.count == 1)
    }

    @Test func theFormMakesAnEvent() {
        var d = EventDraft(day: today, activityID: "str")
        #expect(d.minutes == 45)
        d.hour = 6
        d.minute = 5
        d.note = "  gym  "
        let once = d.event(newID: "n", today: today)
        #expect(once == CalendarEvent(id: "n", activityID: "str", time: "06:05", minutes: 45, repeatRule: .once,
                                      date: today, note: "gym"))
        d.repeatRule = .weekly
        d.weekdays = []
        #expect(!d.canSave)
        d.weekdays = [5, 1]
        let weekly = d.event(newID: "n", today: today)
        #expect(weekly.weekdays == [1, 5])
        #expect(weekly.date == nil)
        #expect(weekly.from == today)
        #expect(weekly.repeatText == "Mon, Fri")
    }

    @Test func editingKeepsWhatTheFormDoesNotShow() {
        var e = weekly()
        e.skipped = [today]
        e.title = "Class"
        var d = EventDraft(e, on: today)
        #expect(d.event(newID: "x", today: today) == e)
        d.activityID = "walk"
        #expect(d.event(newID: "x", today: today).title == "")
        #expect(d.event(newID: "x", today: today).id == "a")
    }

    @Test func theMonthStartsUnderItsWeekday() {
        let grid = today.monthGrid
        #expect(grid.prefix(5) == [nil, nil, nil, nil, today])
        #expect(grid.compactMap { $0 }.count == 31)
        #expect(ISODay("2024-02-29")!.firstOfMonth == ISODay("2024-02-01")!)
        #expect(ISODay("2024-02-29")!.monthGrid.compactMap { $0 }.last == ISODay("2024-02-29")!)
    }
}
