import Foundation
import Testing
@testable import PonumikaCore

@Suite struct HeartTallyTests {
    private let t0 = Date(timeIntervalSince1970: 1_000)

    @Test func averageHighestAndZones() {
        var t = HeartTally()
        t.add(bpm: 100, at: t0, max: 200)
        t.add(bpm: 140, at: t0.addingTimeInterval(10), max: 200)
        #expect(t.summary == HeartSummary(average: 120, highest: 140, zones: [10, 0, 0, 0, 0]))
        #expect(t.bpm(at: t0.addingTimeInterval(20)) == 140)
        #expect(t.bpm(at: t0.addingTimeInterval(60)) == nil)
    }

    @Test func nothingMeasuredIsNoSummary() {
        #expect(HeartTally().summary == nil)
        #expect(HeartTally().bpm(at: t0) == nil)
    }

    @Test func repeatsAndNonsenseAreIgnored() {
        var t = HeartTally()
        t.add(bpm: 100, at: t0, max: 200)
        t.add(bpm: 160, at: t0, max: 200)
        t.add(bpm: 0, at: t0.addingTimeInterval(1), max: 200)
        t.add(bpm: 900, at: t0.addingTimeInterval(2), max: 200)
        #expect(t.summary?.highest == 100)
    }

    @Test func aPauseShowsTheNumberButAddsNothing() {
        var t = HeartTally()
        t.add(bpm: 150, at: t0, max: 200)
        t.setPaused(true)
        t.add(bpm: 90, at: t0.addingTimeInterval(5), max: 200)
        #expect(t.bpm(at: t0.addingTimeInterval(6)) == 90)
        t.setPaused(false)
        t.add(bpm: 150, at: t0.addingTimeInterval(10), max: 200)
        #expect(t.summary == HeartSummary(average: 150, highest: 150, zones: [0, 0, 0, 0, 0]))
    }

    @Test func strapDataInBothSizes() {
        #expect(HeartRateMeasurement.bpm(Data([0x00, 72])) == 72)
        #expect(HeartRateMeasurement.bpm(Data([0x01, 0x2C, 0x00])) == 44)
        #expect(HeartRateMeasurement.bpm(Data([0x06, 72])) == 72)
        #expect(HeartRateMeasurement.bpm(Data([0x04, 72])) == nil)
        #expect(HeartRateMeasurement.bpm(Data([0x01, 72])) == nil)
        #expect(HeartRateMeasurement.bpm(Data([0x00, 0])) == nil)
        #expect(HeartRateMeasurement.bpm(Data()) == nil)
    }
}
