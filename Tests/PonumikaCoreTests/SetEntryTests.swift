import Testing
@testable import PonumikaCore

@Suite struct SetEntryTests {
    @Test func buttonsMoveRepsByOneAndWeightByFiveLb() {
        var e = SetEntry(reps: 8, weight: 100)
        e.press(1);  #expect(e.reps == 9)
        e.press(-3); #expect(e.reps == 6)
        e.focus = .weight
        e.press(1);  #expect(e.weight == 105)
        e.press(-2); #expect(e.weight == 95)
    }

    @Test func metricWeightMovesByTwoPointFiveKg() {
        var e = SetEntry(reps: 8, weight: 60, useMetric: true)
        e.focus = .weight
        e.press(1)
        #expect(e.weight == 62.5)
        e.press(-1)
        #expect(e.weight == 60)
    }

    @Test func crownMovesRepsByOneAndFineTunesWeightByHalf() {
        var e = SetEntry(reps: 10, weight: 50)
        e.turnCrown(2);  #expect(e.reps == 12)
        e.turnCrown(-1); #expect(e.reps == 11)
        e.focus = .weight
        e.turnCrown(1);  #expect(e.weight == 50.5)
        e.turnCrown(-3); #expect(e.weight == 49)
    }

    @Test func nothingGoesBelowZero() {
        var e = SetEntry(reps: 1, weight: 2)
        e.press(-5); #expect(e.reps == 0)
        e.focus = .weight
        e.press(-5); #expect(e.weight == 0)
        e.turnCrown(-9); #expect(e.weight == 0)
        #expect(SetEntry(reps: -4, weight: -1).reps == 0)
        #expect(SetEntry(reps: -4, weight: -1).weight == 0)
    }

    @Test func weightStaysOnHalfSteps() {
        var e = SetEntry(reps: 5, weight: 100.3)
        e.focus = .weight
        e.turnCrown(1)
        #expect((e.weight * 2).rounded() == e.weight * 2)
    }

    @Test func focusToggles() {
        var e = SetEntry()
        #expect(e.focus == .reps)
        e.toggleFocus(); #expect(e.focus == .weight)
        e.toggleFocus(); #expect(e.focus == .reps)
    }

    @Test func nextSetStartsFromTheLastOne() {
        let last = LoggedSet(reps: 9, weight: 135)
        let a = SetEntry.next(after: last, rangeLow: 8, carriedWeight: 100)
        #expect(a.reps == 9 && a.weight == 135)
        let b = SetEntry.next(after: nil, rangeLow: 8, carriedWeight: 100)
        #expect(b.reps == 8 && b.weight == 100)
    }
}
