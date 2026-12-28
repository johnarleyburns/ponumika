import Foundation
import Testing
@testable import PonumikaCore

@Suite struct RunSessionTests {
    private let t0 = Date(timeIntervalSince1970: 1_000_000)
    private func at(_ s: Double) -> Date { t0.addingTimeInterval(s) }

    @Test func elapsedFollowsTheWallClock() {
        let s = RunSession(activityID: "walk", duration: .fixed(seconds: 600), startedAt: t0)
        #expect(s.state == .running)
        #expect(s.elapsed(at: at(0)) == 0)
        #expect(s.elapsed(at: at(125.9)) == 125)
        #expect(s.displaySeconds(at: at(125.9)) == 475)
    }

    @Test func aSuspendedAppStillGetsTheRightTime() {
        // Nothing ticked for twenty minutes; the next read is still correct.
        let s = RunSession(activityID: "walk", duration: .indefinite, startedAt: t0)
        #expect(s.elapsed(at: at(1200)) == 1200)
        #expect(s.displaySeconds(at: at(1200)) == 1200)
    }

    @Test func pauseFreezesAndResumeSkipsThePause() {
        var s = RunSession(activityID: "yoga", duration: .fixed(seconds: 1800), startedAt: t0)
        s.pause(at: at(100))
        #expect(s.state == .paused)
        #expect(s.elapsed(at: at(100)) == 100)
        #expect(s.elapsed(at: at(500)) == 100)
        s.resume(at: at(500))
        #expect(s.state == .running)
        #expect(s.elapsed(at: at(560)) == 160)
    }

    @Test func pausingTwiceOrResumingWhenRunningChangesNothing() {
        var s = RunSession(activityID: "yoga", duration: .indefinite, startedAt: t0)
        s.resume(at: at(10))
        #expect(s.elapsed(at: at(20)) == 20)
        s.pause(at: at(30))
        s.pause(at: at(90))
        s.resume(at: at(100))
        #expect(s.elapsed(at: at(110)) == 40)
    }

    @Test func fixedNeverExceedsItsLengthAndIsComplete() {
        let s = RunSession(activityID: "str", duration: .fixed(seconds: 60), startedAt: t0)
        #expect(!s.isComplete(at: at(59)))
        #expect(s.isComplete(at: at(60)))
        #expect(s.elapsed(at: at(9999)) == 60)
        #expect(s.displaySeconds(at: at(9999)) == 0)
    }

    @Test func indefiniteNeverCompletes() {
        let s = RunSession(activityID: "read", duration: .indefinite, startedAt: t0)
        #expect(!s.isComplete(at: at(1_000_000)))
    }

    @Test func finishFreezesTheTimeEvenIfPaused() {
        var a = RunSession(activityID: "run", duration: .indefinite, startedAt: t0)
        a.finish(at: at(300))
        #expect(a.state == .finished)
        #expect(a.elapsed(at: at(900)) == 300)
        a.pause(at: at(950))
        a.resume(at: at(990))
        #expect(a.state == .finished)
        #expect(a.elapsed(at: at(1000)) == 300)

        var b = RunSession(activityID: "run", duration: .indefinite, startedAt: t0)
        b.pause(at: at(100))
        b.finish(at: at(400))
        #expect(b.elapsed(at: at(500)) == 100)
    }

    @Test func clockGoingBackwardsNeverGivesNegativeTime() {
        let s = RunSession(activityID: "run", duration: .indefinite, startedAt: t0)
        #expect(s.elapsed(at: at(-50)) == 0)
    }
}
