import Foundation
import Testing
@testable import PonumikaCore

@Suite struct MuscleCoverageTests {
    private func done(_ id: String, _ n: Int) -> LoggedExercise {
        LoggedExercise(exerciseID: id, name: id, sets: Array(repeating: LoggedSet(reps: 8, weight: 20), count: n))
    }
    private func muscles(_ id: String) -> MuscleMap? {
        ["row": MuscleMap(primary: ["lats", "middle_back"], secondary: ["biceps"]), "curl": MuscleMap(primary: ["biceps"], secondary: ["forearms"])][id]
    }

    @Test func wholeAndHalfSets() {
        let c = MuscleCoverage([done("row", 3), done("curl", 2), done("stretch", 9)], muscles: muscles)
        #expect(c.groups.first { $0.name == "Back" }?.sets == 3) // two muscles of one group count once
        #expect(c.groups.first { $0.name == "Biceps" }?.sets == 3.5)
        #expect(c.groups.first { $0.name == "Chest" }?.sets == 0)
        #expect(c.map.primary == ["lats", "middle_back", "biceps"])
        #expect(c.map.secondary == ["forearms"])
        #expect(MuscleCoverage([done("stretch", 2)], muscles: muscles).isEmpty)
    }

    @Test func onlyThisWeek() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        let now = Date(timeIntervalSince1970: 1_798_804_800)
        let today = try #require(ISODay(date: now, calendar: calendar))
        func run(_ daysAgo: Double) -> RunRecord {
            RunRecord(id: "\(daysAgo)", activityID: "str", startedAt: now.addingTimeInterval(-daysAgo * 86_400), seconds: 600, completed: true, strength: [done("curl", 2)])
        }
        let c = MuscleCoverage.week([run(0), run(6), run(7)], today: today, calendar: calendar, muscles: muscles)
        #expect(c.groups.first { $0.name == "Biceps" }?.sets == 4)
    }
}
