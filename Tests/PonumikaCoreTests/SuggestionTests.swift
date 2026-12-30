import Foundation
import Testing
@testable import PonumikaCore

@Suite struct SuggestionTests {
    private var calendar: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        return c
    }

    private func date(_ day: Int, _ hour: Int) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour))!
    }

    @Test func lateEveningSuggestsTheWindDown() {
        // Friday 18 December, 22:00, nothing logged: the prototype's "15-minute wind-down".
        let top = SuggestionEngine.ranked(now: date(18, 22), history: [], calendar: calendar)[0]
        #expect(top.activityID == "sleep")
        #expect(top.title == "15-minute wind-down")
        #expect(top.reasons == ["Time to wind down"])
    }

    @Test func windDownIsOnlyOfferedAtNight() {
        let noon = SuggestionEngine.ranked(now: date(18, 12), history: [], calendar: calendar)
        #expect(!noon.contains { $0.activityID == "sleep" })
        #expect(!noon.contains { $0.activityID == "drive" })
    }

    @Test func somethingElseHasSeveralDifferentChoices() {
        let list = SuggestionEngine.ranked(now: date(18, 8), history: [], calendar: calendar)
        #expect(list.count >= 6)
        #expect(Set(list.prefix(6).map(\.activityID)).count == 6)
    }

    @Test func recentStrengthIsRestedAndLengthFollowsYourHistory() {
        let ran = RunRecord(id: "a", activityID: "str", startedAt: date(18, 7), seconds: 50 * 60, completed: true)
        let list = SuggestionEngine.ranked(now: date(18, 18), history: [ran], calendar: calendar)
        #expect(list.first { $0.activityID == "str" } != nil)
        #expect(list[0].activityID != "str")
        #expect(SuggestionEngine.typicalMinutes("str", history: [ran]) == 50)
        #expect(SuggestionEngine.typicalMinutes("walk", history: []) == 20)
    }
}
