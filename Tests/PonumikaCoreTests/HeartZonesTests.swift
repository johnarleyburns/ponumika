import Foundation
import Testing
@testable import PonumikaCore

@Suite struct HeartZonesTests {
    @Test func zonesAreSharesOfTheMaximum() {
        #expect(HeartZones.zone(bpm: 94, max: 190) == nil)
        #expect(HeartZones.zone(bpm: 95, max: 190) == 1)
        #expect(HeartZones.zone(bpm: 133, max: 190) == 3)
        #expect(HeartZones.zone(bpm: 189, max: 190) == 5)
        #expect(HeartZones.zone(bpm: 220, max: 190) == 5)
        #expect(HeartZones.zone(bpm: 0, max: 190) == nil)
    }

    @Test func rangesMeetAndAgreeWithTheZone() {
        for max in [150, 177, 190, 201] {
            for z in 1...5 {
                let r = HeartZones.range(zone: z, max: max)
                #expect(HeartZones.zone(bpm: r.lowerBound, max: max) == z)
                #expect(HeartZones.zone(bpm: r.upperBound, max: max) == z)
                if z < 5 { #expect(HeartZones.range(zone: z + 1, max: max).lowerBound == r.upperBound + 1) }
            }
        }
    }

    @Test func timeGoesToTheZoneYouWereIn() {
        let start = Date(timeIntervalSince1970: 0)
        var clock = ZoneClock()
        clock.add(bpm: 120, at: start, max: 190)                              // Z2
        clock.add(bpm: 150, at: start.addingTimeInterval(5), max: 190)        // Z3
        clock.add(bpm: 150, at: start.addingTimeInterval(10), max: 190)
        clock.add(bpm: 60, at: start.addingTimeInterval(100), max: 190)       // a gap counts 15 s
        clock.add(bpm: 60, at: start.addingTimeInterval(105), max: 190)       // below every zone
        #expect(clock.whole == [0, 5, 20, 0, 0])
    }

    @Test func aPauseBelongsToNoZone() {
        let start = Date(timeIntervalSince1970: 0)
        var clock = ZoneClock()
        clock.add(bpm: 120, at: start, max: 190)
        clock.pause()
        clock.add(bpm: 120, at: start.addingTimeInterval(8), max: 190)
        #expect(clock.whole == [0, 0, 0, 0, 0])
    }

    @Test func heartFromEarlierBuildsStillLoads() throws {
        let h = try JSONDecoder().decode(HeartSummary.self, from: Data(#"{"average":110,"highest":130}"#.utf8))
        #expect(h.zones == nil)
    }
}
