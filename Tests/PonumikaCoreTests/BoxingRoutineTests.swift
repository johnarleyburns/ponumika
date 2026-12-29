import Testing
@testable import PonumikaCore

@Suite struct BoxingRoutineTests {
    @Test func amateurIsTheDefaultAndProDoublesEverySection() {
        #expect(BoxingSettings().kind == .amateur)
        #expect(BoxingSettings().rounds == [2, 2, 4, 1, 1])
        var pro = BoxingSettings(); pro.kind = .pro
        #expect(pro.rounds == [4, 4, 8, 2, 2])
        #expect(zip(BoxingRoutineKind.amateur.rounds!, BoxingRoutineKind.pro.rounds!).allSatisfy { $1 == $0 * 2 })
    }

    @Test func amateurTotalsMatchThePrototype() {
        let s = BoxingSettings()                     // 10 rounds x 120 s, 9 rests x 30 s, 5 + 5 min
        #expect(BoxingPlan.totalRounds(s) == 10)
        #expect(BoxingPlan.totalSeconds(s) == 300 + 300 + 10 * 120 + 9 * 30)
        #expect(BoxingPlan.totalSeconds(s) == 2070)
    }

    @Test func stepsTileTheWholeWorkoutWithoutGaps() {
        let steps = BoxingPlan.steps(BoxingSettings())
        #expect(steps.first?.kind == .warmUp)
        #expect(steps.last?.kind == .coolDown)
        #expect(steps.first?.startSecond == 0)
        for (a, b) in zip(steps, steps.dropFirst()) { #expect(a.endSecond == b.startSecond) }
        #expect(steps.last?.endSecond == BoxingPlan.totalSeconds(BoxingSettings()))
        #expect(steps.filter { $0.kind == .work }.count == 10)
        #expect(steps.filter { $0.kind == .rest }.count == 9)       // none after the last round
    }

    @Test func roundsRunInSectionOrderAndRestsSayWhatIsNext() {
        let steps = BoxingPlan.steps(BoxingSettings())
        let work = steps.filter { $0.kind == .work }
        #expect(work.map { $0.section! } == [.rope, .rope, .shadow, .shadow, .heavy, .heavy, .heavy, .heavy, .speed, .abs])
        #expect(work.map(\.overall) == Array(1...10))
        let firstRest = steps.first { $0.kind == .rest }!
        #expect(firstRest.next == "Jump rope, round 2 of 2")
        let afterRope = steps.filter { $0.kind == .rest }[1]
        #expect(afterRope.next == "Shadow boxing, round 1 of 2")
    }

    @Test func roundAndRestAreAlwaysConfigurable() {
        var s = BoxingSettings()
        s.roundSeconds = 180; s.restSeconds = 60
        let steps = BoxingPlan.steps(s)
        #expect(steps.filter { $0.kind == .work }.allSatisfy { $0.seconds == 180 })
        #expect(steps.filter { $0.kind == .rest }.allSatisfy { $0.seconds == 60 })
    }

    @Test func warmUpAndCoolDownCanBeTurnedOff() {
        var s = BoxingSettings()
        s.warmUpSeconds = 0; s.coolDownSeconds = 0
        let steps = BoxingPlan.steps(s)
        #expect(steps.first?.kind == .work && steps.last?.kind == .work)
    }

    @Test func customSkipsEmptySectionsAndClampsValues() {
        var s = BoxingSettings()
        s.kind = .custom
        s.customRounds = [0, 0, 2, 0, 1]
        let steps = BoxingPlan.steps(s)
        let work = steps.filter { $0.kind == .work }
        #expect(work.map { $0.section! } == [.heavy, .heavy, .abs])
        #expect(steps.filter { $0.kind == .rest }.last?.next == "Ab work, round 1 of 1")
        s.roundSeconds = 1; s.restSeconds = 9999; s.warmUpSeconds = -5
        let c = s.clamped()
        #expect(c.roundSeconds == 15 && c.restSeconds == 180 && c.warmUpSeconds == 0)
        s.customRounds = [1]                          // wrong length falls back to the default
        #expect(s.clamped().customRounds == [2, 2, 4, 1, 1])
    }

    @Test func focusLinesCycleWhenARoundHasNoLineOfItsOwn() {
        var s = BoxingSettings(); s.kind = .pro
        let heavy = BoxingPlan.steps(s).filter { $0.section == .heavy && $0.kind == .work }
        #expect(heavy.count == 8)
        #expect(Set(heavy.map(\.focus)).count == 8)
        let rope = BoxingPlan.steps(s).filter { $0.section == .rope && $0.kind == .work }
        #expect(rope.count == 4 && Set(rope.map(\.focus)).count == 4)
        var many = BoxingSettings(); many.kind = .custom; many.customRounds = [0, 0, 0, 5, 0]
        let speed = BoxingPlan.steps(many).filter { $0.kind == .work }
        #expect(speed[2].focus == speed[0].focus)
    }

    @Test func stepLookupFollowsTheClock() {
        let steps = BoxingPlan.steps(BoxingSettings())
        #expect(BoxingPlan.step(at: 0, in: steps)?.kind == .warmUp)
        #expect(BoxingPlan.step(at: 299, in: steps)?.kind == .warmUp)
        #expect(BoxingPlan.step(at: 300, in: steps)?.kind == .work)
        #expect(BoxingPlan.step(at: 420, in: steps)?.kind == .rest)
        #expect(BoxingPlan.step(at: 999_999, in: steps)?.kind == .coolDown)
        #expect(BoxingPlan.step(at: -5, in: steps)?.kind == .warmUp)
        #expect(BoxingPlan.step(at: 0, in: []) == nil)
    }
}
