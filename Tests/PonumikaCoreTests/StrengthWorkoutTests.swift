import Foundation
import Testing
@testable import PonumikaCore

@Suite struct StrengthWorkoutTests {
    private let t0 = Date(timeIntervalSince1970: 1_000)

    private func item(_ id: String, sets: Int = 2, rest: Int = 60) -> PlannedExercise {
        PlannedExercise(exerciseID: id, sets: sets, reps: 8...12, restSeconds: rest)
    }

    @Test func goalDefaultsForCompoundAndIsolation() {
        let squat = PlannedExercise.make(exerciseID: "s", compound: true, stretching: false, goal: .strength)
        #expect(squat.sets == 4 && squat.reps == 3...6 && squat.restSeconds == 150)
        let curl = PlannedExercise.make(exerciseID: "c", compound: false, stretching: false, goal: .strength)
        #expect(curl.sets == 3 && curl.reps == 6...10 && curl.restSeconds == 120)
        let endCurl = PlannedExercise.make(exerciseID: "c", compound: false, stretching: false, goal: .endurance)
        #expect(endCurl.sets == 2 && endCurl.restSeconds == 45)
        let hypLift = PlannedExercise.make(exerciseID: "h", compound: true, stretching: false, goal: .muscle)
        #expect(hypLift.sets == 3 && hypLift.reps == 8...12 && hypLift.restSeconds == 90)
        let stretch = PlannedExercise.make(exerciseID: "x", compound: true, stretching: true, goal: .muscle)
        #expect(stretch.isTimed && stretch.sets == 1 && stretch.reps == 30...30 && stretch.restSeconds == 10)
    }

    @Test func loggingASetStartsTheRestThenAdvances() {
        var w = StrengthWorkout(items: [item("a", sets: 2, rest: 90), item("b", sets: 1, rest: 30)])
        w.start()
        let ok1 = w.logSet(reps: 10, weight: 100, at: t0)
        #expect(ok1)
        #expect(w.currentIndex == 0)
        #expect(w.restRemaining(at: t0) == 90)
        #expect(w.restRemaining(at: t0.addingTimeInterval(89.2)) == 1)
        #expect(w.restRemaining(at: t0.addingTimeInterval(90)) == nil)
        let ok2 = w.logSet(reps: 9, weight: 100, at: t0.addingTimeInterval(100))
        #expect(ok2)
        #expect(w.currentIndex == 1)                     // a is done, on to b
        #expect(w.restRemaining(at: t0.addingTimeInterval(100)) == 90)
        let ok3 = w.logSet(reps: 12, weight: 50, at: t0.addingTimeInterval(300))
        #expect(ok3)
        #expect(w.isComplete)
        #expect(w.restRemaining(at: t0.addingTimeInterval(300)) == nil)
        let ok4 = w.logSet(reps: 1, weight: 1, at: t0.addingTimeInterval(400))
        #expect(!ok4)
    }

    @Test func skipRestClearsIt() {
        var w = StrengthWorkout(items: [item("a")])
        w.start()
        w.logSet(reps: 10, weight: 0, at: t0)
        w.skipRest()
        #expect(w.restRemaining(at: t0) == nil)
    }

    @Test func negativeNumbersAreClamped() {
        var w = StrengthWorkout(items: [item("a")])
        w.logSet(reps: -3, weight: -5, at: t0)
        #expect(w.items[0].done == [LoggedSet(reps: 0, weight: 0)])
    }

    @Test func nextUnfinishedWrapsAndSkipsFinished() {
        var w = StrengthWorkout(items: [item("a", sets: 1), item("b", sets: 1), item("c", sets: 1)])
        w.start()
        w.go(to: 2)
        w.logSet(reps: 5, weight: 1, at: t0)             // c done; wraps to a
        #expect(w.currentIndex == 0)
        #expect(w.nextUnfinished(after: 0) == 1)
        w.logSet(reps: 5, weight: 1, at: t0)
        #expect(w.currentIndex == 1)
        #expect(StrengthWorkout().nextUnfinished(after: 0) == nil)
    }

    @Test func addGoesAfterTheCurrentOneWhileRunning() {
        var w = StrengthWorkout(items: [item("a"), item("b")])
        w.add(item("c"))
        #expect(w.items.map(\.exerciseID) == ["a", "b", "c"])
        w.start()
        w.add(item("d"))
        #expect(w.items.map(\.exerciseID) == ["a", "d", "b", "c"])
    }

    @Test func removeKeepsTheCurrentExercise() {
        var w = StrengthWorkout(items: [item("a"), item("b"), item("c")])
        w.go(to: 2)
        w.remove(at: 0)
        #expect(w.current?.exerciseID == "c")
        w.remove(at: 1)                                   // the current one
        #expect(w.currentIndex == 0)
        w.remove(at: 9)                                   // out of range: nothing
        #expect(w.items.count == 1)
    }

    @Test func moveFollowsTheCurrentExercise() {
        var w = StrengthWorkout(items: [item("a"), item("b"), item("c")])
        w.go(to: 1)
        w.move(1, by: 1)
        #expect(w.items.map(\.exerciseID) == ["a", "c", "b"])
        #expect(w.current?.exerciseID == "b")
        w.move(0, by: -1)                                 // off the top: nothing
        #expect(w.items.map(\.exerciseID) == ["a", "c", "b"])
        w.move(0, by: 1)                                  // swaps with the current one
        #expect(w.current?.exerciseID == "b")
        #expect(w.currentIndex == 2)
    }

    @Test func swapBeforeStartingReplacesInPlace() {
        var w = StrengthWorkout(items: [item("a", sets: 3, rest: 75), item("b")])
        w.swap(at: 0, with: item("z", sets: 9, rest: 9))
        #expect(w.items[0].exerciseID == "z")
        #expect(w.items[0].sets == 3 && w.items[0].restSeconds == 75)
    }

    @Test func swapMidExerciseSplitsTheSets() {
        var w = StrengthWorkout(items: [item("a", sets: 4), item("b")])
        w.start()
        w.logSet(reps: 8, weight: 60, at: t0)
        w.logSet(reps: 8, weight: 60, at: t0)
        w.swap(at: 0, with: item("z", sets: 1))
        #expect(w.items.map(\.exerciseID) == ["a", "z", "b"])
        #expect(w.items[0].sets == 2 && w.items[0].isFinished)
        #expect(w.items[1].sets == 2)
        #expect(w.currentIndex == 1)
        #expect(w.items[0].done.count == 2)               // history is kept
    }

    @Test func theNameTravelsWithTheItemForTheWatch() throws {
        let made = PlannedExercise.make(exerciseID: "x", name: "Back Squat", compound: true, stretching: false, goal: .muscle)
        #expect(made.name == "Back Squat")
        let data = try JSONEncoder().encode(StrengthWorkout(items: [made]))
        #expect(try JSONDecoder().decode(StrengthWorkout.self, from: data).items[0].name == "Back Squat")
    }

    @Test func freeSetsNeverRunOutDuringARealWorkout() {
        var w = StrengthWorkout(items: [PlannedExercise.freeSets])
        w.start()
        for _ in 0..<20 { w.logSet(reps: 8, weight: 50, at: t0) }
        #expect(!w.isComplete)
        #expect(w.items[0].done.count == 20)
    }

    @Test func emptyWorkoutIsNeverComplete() {
        #expect(!StrengthWorkout().isComplete)
        #expect(StrengthWorkout().current == nil)
    }

    @Test func roundTripsThroughJSON() throws {
        var w = StrengthWorkout(items: [item("a")])
        w.start()
        w.logSet(reps: 8, weight: 42.5, at: t0)
        let data = try JSONEncoder().encode(w)
        #expect(try JSONDecoder().decode(StrengthWorkout.self, from: data) == w)
    }
}
