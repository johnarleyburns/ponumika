import Testing
@testable import PonumikaCore

@Suite struct RunClockTests {
    @Test func fixedCountsDown() {
        let c = RunClock(duration: .fixed(seconds: 600))
        #expect(c.displaySeconds(elapsed: 0) == 600)
        #expect(c.displaySeconds(elapsed: 599) == 1)
        #expect(c.displaySeconds(elapsed: 900) == 0)
        #expect(c.isFinished(elapsed: 600))
    }

    @Test func indefiniteCountsUpAndNeverFinishes() {
        let c = RunClock(duration: .indefinite)
        #expect(c.displaySeconds(elapsed: 125) == 125)
        #expect(!c.isFinished(elapsed: 10_000_000))
    }

    @Test func tipsCycleEveryThirtyMinutes() {
        let c = RunClock(duration: .indefinite)
        #expect(c.tipIndex(elapsed: 0, count: 3) == 0)
        #expect(c.tipIndex(elapsed: 1800, count: 3) == 1)
        #expect(c.tipIndex(elapsed: 5400, count: 3) == 0)
        #expect(c.tipIndex(elapsed: 10, count: 0) == nil)
    }

    @Test func tipWithoutSourceIsFlagged() {
        #expect(Tip(text: "x", source: nil).needsSourceFlag)
        #expect(!Tip(text: "x", source: TipSource(title: "t", url: nil)).needsSourceFlag)
    }
}
