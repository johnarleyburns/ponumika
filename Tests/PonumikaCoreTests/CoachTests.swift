import Foundation
import Testing
@testable import PonumikaCore

@Suite struct CoachTests {
    private var calendar: Calendar { var c = Calendar(identifier: .gregorian); c.timeZone = TimeZone(identifier: "UTC")!; return c }
    private let evening = Date(timeIntervalSince1970: 1_798_826_400) // 2027-01-01 18:00 UTC

    @Test func goalLeansToday() {
        func place(_ id: String, _ goal: CoachGoal) -> Int {
            SuggestionEngine.ranked(now: evening, history: [], goal: goal, calendar: calendar).firstIndex { $0.activityID == id }!
        }
        #expect(place("run", .endurance) < place("run", .general))
        let top = SuggestionEngine.ranked(now: evening, history: [], goal: .strength, calendar: calendar)[0]
        #expect(top.activityID == "str")
        #expect(top.reasons.contains("Fits your goal: Strength"))
    }

    @Test func aLowDayIsGentleAndOnlyThatDay() throws {
        let today = try #require(ISODay(date: evening, calendar: calendar))
        let low = SuggestionEngine.ranked(now: evening, history: [], readiness: Readiness(day: today, feeling: 2), calendar: calendar)
        #expect(!["str", "box", "run"].contains(low[0].activityID))
        let usual = SuggestionEngine.ranked(now: evening, history: [], calendar: calendar)
        let yesterday = Readiness(day: today.adding(days: -1), feeling: 1)
        #expect(SuggestionEngine.ranked(now: evening, history: [], readiness: yesterday, calendar: calendar) == usual)
        // A high day never forces a hard one.
        #expect(SuggestionEngine.ranked(now: evening, history: [], readiness: Readiness(day: today, feeling: 5), calendar: calendar) == usual)
    }

    @Test func experienceChangesSets() {
        let item = PlannedExercise.make(exerciseID: "a", compound: true, stretching: false, goal: .muscle)
        #expect(CoachExperience.beginner.adjust(item).sets == 2)
        #expect(CoachExperience.intermediate.adjust(item) == item)
        #expect(CoachExperience.advanced.adjust(item).sets == 4)
        let hold = PlannedExercise.make(exerciseID: "a", compound: false, stretching: true, goal: .muscle)
        #expect(CoachExperience.advanced.adjust(hold) == hold)
    }

    @Test func oneRepMax() throws {
        #expect(FitnessTest.oneRepMax(weight: 100, reps: 1) == 100)
        #expect(abs(try #require(FitnessTest.oneRepMax(weight: 100, reps: 10)) - 133.33) < 0.01)
        #expect(FitnessTest.oneRepMax(weight: 100, reps: 11) == nil)
        #expect(FitnessTest.oneRepMax(weight: 0, reps: 5) == nil)
    }

    @Test func testLog() throws {
        var log = TestLog()
        let day = 86_400.0
        #expect(log.daysToRetest(.plank, now: evening) == nil)
        log.add(TestResult(id: "b", at: evening, value: 60), to: .plank)
        log.add(TestResult(id: "a", at: evening.addingTimeInterval(-9 * day), value: 50), to: .plank)
        log.add(TestResult(at: evening, value: 0), to: .plank)
        #expect(log.results(.plank).map(\.id) == ["a", "b"])
        #expect(log.daysToRetest(.plank, now: evening) == 42)
        #expect(log.daysToRetest(.plank, now: evening.addingTimeInterval(50 * day)) == 0)
        let back = try JSONDecoder().decode(TestLog.self, from: JSONEncoder().encode(log))
        #expect(back == log)
        log.remove(id: "b", from: .plank)
        #expect(log.results(.plank).count == 1)
    }

    @Test func racePlanNeverJumps() {
        for goal in RaceGoal.allCases {
            for count in [1, 2, 3, 8, 20, 30] {
                let plan = RacePlan(goal: goal, weeks: count, longest: 6_000)
                #expect(plan.weeks.count == count)
                #expect(plan.weeks.last?.phase == .taper)
                var longest = 6_000.0
                for w in plan.weeks {
                    #expect(w.meters <= longest * 1.1 + 0.001)
                    longest = max(longest, w.meters)
                }
                #expect(plan.longest <= max(goal.longestRun, 6_000))
            }
        }
        #expect(!RacePlan(goal: .marathon, weeks: 30, longest: 10_000).fallsShort)
        #expect(RacePlan(goal: .marathon, weeks: 8, longest: 6_000).fallsShort)
        #expect(RacePlan(goal: .fiveK, weeks: 4, longest: 0).weeks[0].meters == 3_300)
    }

    @Test func weeksToTheRace() throws {
        let today = try #require(ISODay("2026-12-30"))
        #expect(RacePlan.weeks(from: today, to: try #require(ISODay("2026-12-30"))) == 1)
        #expect(RacePlan.weeks(from: today, to: try #require(ISODay("2027-01-06"))) == 2)
        #expect(RacePlan.weeks(from: today, to: try #require(ISODay("2027-03-10"))) == 11)
        #expect(RacePlan.weeks(from: today, to: try #require(ISODay("2026-12-29"))) == nil)
    }

    @Test func longestRecentRun() {
        func run(_ id: String, _ m: Double, daysAgo: Double, _ activity: String = "run") -> RunRecord {
            RunRecord(id: id, activityID: activity, startedAt: evening.addingTimeInterval(-daysAgo * 86_400), seconds: 1_800,
                      completed: true, outdoor: OutdoorSummary(distanceMeters: m, elevation: nil))
        }
        #expect(RacePlan.longestRun(in: [run("1", 5_000, daysAgo: 3), run("2", 9_000, daysAgo: 40), run("3", 20_000, daysAgo: 1, "cyc")], now: evening) == 5_000)
        #expect(RacePlan.longestRun(in: [], now: evening) == nil)
    }
}
