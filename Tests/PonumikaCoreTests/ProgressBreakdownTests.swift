import Foundation
import Testing
@testable import PonumikaCore

@Suite struct ProgressBreakdownTests {
    private var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        return c
    }
    private func rec(_ id: String, _ day: Int, _ mins: Int) -> RunRecord {
        let date = cal.date(from: DateComponents(year: 2026, month: 12, day: day, hour: 9))!
        return RunRecord(id: "\(id)\(day)\(mins)", activityID: id, startedAt: date, seconds: mins * 60, completed: true)
    }
    private let today = ISODay(year: 2026, month: 12, day: 30)!

    private func make(_ range: ProgressRange, _ recs: [RunRecord]) -> ProgressBreakdown {
        ProgressBreakdown(records: recs, range: range, today: today, calendar: cal) { id in
            id == "str" ? .exercise : (id == "study" ? .focus : nil)
        }
    }

    @Test func rangesFilterByDay() {
        let recs = [rec("str", 30, 20), rec("str", 26, 30), rec("study", 20, 45)]
        #expect(make(.today, recs).loggedSeconds == 20 * 60)
        #expect(make(.week, recs).loggedSeconds == 50 * 60)
        #expect(make(.allTime, recs).loggedSeconds == 95 * 60)
    }

    @Test func groupsAndActivitiesAreTotalled() {
        let b = make(.allTime, [rec("str", 30, 20), rec("str", 26, 30), rec("study", 20, 45)])
        #expect(b.groupSeconds[.exercise] == 50 * 60)
        #expect(b.groupSeconds[.focus] == 45 * 60)
        #expect(b.activities.first?.activityID == "str")
        #expect(b.activities.first?.sessions == 2)
    }

    @Test func uncategorizedIsWakingTimeNotLogged() {
        let b = make(.week, [rec("str", 30, 60)])
        #expect(b.uncategorizedSeconds(wakingHoursPerDay: 16) == (7 * 16 - 1) * 3600)
        #expect(make(.week, []).uncategorizedSeconds(wakingHoursPerDay: 16) == 112 * 3600)
        #expect(make(.today, [rec("str", 30, 20 * 60)]).uncategorizedSeconds(wakingHoursPerDay: 16) == 0)
    }

    @Test func allTimeSpansFromFirstRecord() {
        #expect(make(.allTime, [rec("str", 20, 10)]).days == 11)
    }
}
