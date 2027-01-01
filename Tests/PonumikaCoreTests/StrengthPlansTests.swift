import Foundation
import Testing
@testable import PonumikaCore

@Suite struct StrengthPlansTests {
    private let t0 = Date(timeIntervalSince1970: 1_798_800_000)

    private func item(_ id: String, sets: Int = 2) -> PlannedExercise {
        PlannedExercise(exerciseID: id, name: id.uppercased(), sets: sets, reps: 8...12, restSeconds: 60)
    }

    private func calendar(_ zone: String) -> Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: zone)!
        return c
    }

    @Test func theDayChangesAtLocalMidnight() {
        let c = calendar("America/Chicago")
        let late = c.date(from: DateComponents(year: 2027, month: 1, day: 1, hour: 23))!
        let early = c.date(from: DateComponents(year: 2027, month: 1, day: 1, hour: 1))!
        let next = c.date(from: DateComponents(year: 2027, month: 1, day: 2, hour: 0, minute: 5))!
        #expect(StrengthPlans.day(of: late, calendar: c) == StrengthPlans.day(of: early, calendar: c))
        #expect(StrengthPlans.day(of: next, calendar: c) == StrengthPlans.day(of: early, calendar: c) + 1)
    }

    @Test func thePlanIsTheDaysOwnThenGoesRound() {
        let plans = StrengthPlans(days: [.init(day: 11, items: [item("b")]), .init(day: 10, items: [item("a")]),
                                         .init(day: 12, items: [])])
        #expect(plans.plan(for: 10)?.items.first?.exerciseID == "a")
        #expect(plans.plan(for: 11)?.items.first?.exerciseID == "b")
        #expect(plans.plan(for: 12)?.items.first?.exerciseID == "a")
        #expect(plans.plan(for: 9)?.items.first?.exerciseID == "b")
        #expect(StrengthPlans(days: []).plan(for: 10) == nil)
    }

    @Test func plansSurviveTheTripToTheWatch() throws {
        let plans = StrengthPlans(days: [.init(day: 1, items: [item("a")], last: ["a": LoggedSet(reps: 8, weight: 45, effort: 7)])])
        let back = try JSONDecoder().decode(StrengthPlans.self, from: JSONEncoder().encode(plans))
        #expect(back == plans)
    }

    @Test func loggedSetsReachHistoryEvenWhenTheSessionWasShort() throws {
        var w = StrengthWorkout(items: [item("a"), item("b")])
        w.start()
        w.logSet(reps: 8, weight: 45, effort: 12, at: t0)
        #expect(w.logged == [LoggedExercise(exerciseID: "a", name: "A", sets: [LoggedSet(reps: 8, weight: 45, effort: 10)])])
        let s = RunSession(activityID: "str", duration: .indefinite, startedAt: t0)
        let r = try #require(RunRecord.make(from: s, now: t0.addingTimeInterval(20), id: "x", strength: w.logged))
        #expect(r.strength?.first?.sets.count == 1)
        #expect(r.isWorthKeeping)
        #expect(RunRecord.make(from: s, now: t0.addingTimeInterval(20), id: "x", strength: []) == nil)
        let back = try JSONDecoder().decode(RunRecord.self, from: JSONEncoder().encode(r))
        #expect(back == r)
    }

    @Test func olderHistoryWithoutSetsStillLoads() throws {
        let old = Data(#"[{"id":"a","activityID":"str","startedAt":0,"seconds":900,"completed":true}]"#.utf8)
        let r = try JSONDecoder().decode([RunRecord].self, from: old)
        #expect(r.first?.strength == nil)
        let oldSet = try JSONDecoder().decode(LoggedSet.self, from: Data(#"{"reps":8,"weight":45}"#.utf8))
        #expect(oldSet == LoggedSet(reps: 8, weight: 45))
    }

    @Test func lastSetComesFromTheNewestSession() {
        func record(_ id: String, _ offset: TimeInterval, _ weight: Double, exercise: String = "a") -> RunRecord {
            RunRecord(id: id, activityID: "str", startedAt: t0.addingTimeInterval(offset), seconds: 600, completed: true,
                      strength: [LoggedExercise(exerciseID: exercise, name: "", sets: [LoggedSet(reps: 5, weight: 1), LoggedSet(reps: 8, weight: weight)])])
        }
        let h = HistorySummary(records: [record("1", 0, 50), record("2", -9_000, 40), record("3", 900, 60, exercise: "b")])
        #expect(h.lastSet(exerciseID: "a")?.weight == 50)
        #expect(h.lastSet(exerciseID: "b")?.weight == 60)
        #expect(h.lastSet(exerciseID: "c") == nil)
    }

    @Test func removingAnExerciseKeepsItsDoneSets() {
        var w = StrengthWorkout(items: [item("a", sets: 3), item("b")])
        w.start()
        w.logSet(reps: 8, weight: 45, at: t0)
        w.remove(at: 0)
        #expect(w.current?.exerciseID == "b")
        #expect(w.logged.map(\.exerciseID) == ["a"])
        #expect(w.items[0].isFinished)
        w.remove(at: 1)
        #expect(w.isComplete)
    }

    @Test func theSameExerciseTwiceIsOneEntry() {
        var w = StrengthWorkout(items: [item("a", sets: 1), item("a", sets: 1)])
        w.start()
        w.logSet(reps: 8, weight: 45, at: t0)
        w.logSet(reps: 6, weight: 45, at: t0)
        #expect(w.logged.count == 1)
        #expect(w.logged.first?.sets.map(\.reps) == [8, 6])
    }

    @Test func aSetReadsInTheChosenUnit() {
        #expect(LoggedSet(reps: 8, weight: 45).text(unit: .lb) == "45 lb × 8")
        #expect(LoggedSet(reps: 8, weight: 45, effort: 7).text(unit: .lb) == "45 lb × 8 @ RPE 7")
        #expect(LoggedSet(reps: 8, weight: 44.092452436).text(unit: .kg) == "20 kg × 8")
        #expect(LoggedSet(reps: 12, weight: 0).text(unit: .lb) == "12 reps")
        #expect(LoggedSet(reps: 30, weight: 0).text(unit: .lb, timed: true) == "30 s")
    }

    @Test func aPauseHoldsTheRest() {
        var w = StrengthWorkout(items: [item("a")])
        w.start()
        w.logSet(reps: 8, weight: 45, at: t0)
        let paused = t0.addingTimeInterval(20)
        #expect(w.restRemaining(at: paused) == 40)
        let back = paused.addingTimeInterval(300)
        w.resumeRest(pausedAt: paused, now: back)
        #expect(w.restRemaining(at: back) == 40)
        // A rest that was already over stays over.
        let later = back.addingTimeInterval(100)
        w.resumeRest(pausedAt: later, now: later.addingTimeInterval(50))
        #expect(w.restRemaining(at: later.addingTimeInterval(50)) == nil)
    }
}
