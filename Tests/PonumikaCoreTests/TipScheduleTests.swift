import Testing
@testable import PonumikaCore

@Suite struct TipScheduleTests {
    private func tip(_ f: Double, _ text: String, sourced: Bool = true) -> TimedTip {
        TimedTip(fraction: f, kind: "k",
                 tip: Tip(text: text, source: sourced ? TipSource(title: "s", url: nil) : nil))
    }

    private var fixed: TipSchedule {
        TipSchedule(duration: .fixed(seconds: 1000),
                    tips: [tip(0, "a"), tip(0.25, "b"), tip(0.5, "c", sourced: false), tip(0.9, "d")])
    }

    @Test func currentIsTheLatestDueTip() {
        #expect(fixed.current(elapsed: 0)?.tip.text == "a")
        #expect(fixed.current(elapsed: 249)?.tip.text == "a")
        #expect(fixed.current(elapsed: 250)?.tip.text == "b")
        #expect(fixed.current(elapsed: 600)?.tip.text == "c")
        #expect(fixed.current(elapsed: 5000)?.tip.text == "d")
    }

    @Test func eachTipFiresExactlyOnce() {
        var last: Int?
        var fired: [String] = []
        for t in 0...1000 {
            for x in fixed.due(after: last, upTo: t) { fired.append(x.tip.text) }
            last = t
        }
        #expect(fired == ["a", "b", "c", "d"])
    }

    @Test func skippedTicksStillFireEveryTipInOrder() {
        // The app was suspended from 10 s to 700 s: b and c are both owed.
        let owed = fixed.due(after: 10, upTo: 700).map(\.tip.text)
        #expect(owed == ["b", "c"])
        #expect(fixed.due(after: 700, upTo: 700).isEmpty)
        #expect(fixed.due(after: nil, upTo: -1).isEmpty)
    }

    @Test func unsourcedTipsAreFlagged() {
        #expect(fixed.current(elapsed: 600)?.tip.needsSourceFlag == true)
        #expect(fixed.current(elapsed: 300)?.tip.needsSourceFlag == false)
    }

    @Test func indefiniteShowsOneTipPerThirtyMinutesAndCycles() {
        let s = TipSchedule(duration: .indefinite, tips: [tip(0, "a"), tip(0, "b"), tip(0, "c")])
        #expect(s.current(elapsed: 0)?.tip.text == "a")
        #expect(s.current(elapsed: 1800)?.tip.text == "b")
        #expect(s.current(elapsed: 5400)?.tip.text == "a")
        #expect(s.due(after: nil, upTo: 0).map(\.tip.text) == ["a"])
        #expect(s.due(after: 0, upTo: 1799).isEmpty)
        #expect(s.due(after: 1799, upTo: 1800).map(\.tip.text) == ["b"])
        #expect(s.due(after: 0, upTo: 3600).map(\.tip.text) == ["b", "c"])
    }

    @Test func noTipsMeansNothingToShow() {
        let s = TipSchedule(duration: .fixed(seconds: 60), tips: [])
        #expect(s.current(elapsed: 10) == nil)
        #expect(s.due(after: nil, upTo: 10).isEmpty)
    }

    @Test func defaultLengthsMatchThePrototype() {
        #expect(ActivityCatalog.defaultMinutes(for: "str") == 30)
        #expect(ActivityCatalog.defaultMinutes(for: "med") == 10)
    }
}
