import Foundation
import Testing
@testable import PonumikaCore

@Suite struct RouteTests {
    /// About `meters` north of a start point.
    private func point(_ t: Double, north meters: Double, elevation: Double = 0, accuracy: Double = 5) -> RoutePoint {
        RoutePoint(t: t, lat: 29.76 + meters / 111_195, lon: -95.37, elevation: elevation, accuracy: accuracy)
    }

    private func walk(_ n: Int, elevation: (Int) -> Double = { _ in 0 }) -> RouteTrack {
        var track = RouteTrack(figureID: "walk")
        for i in 0..<n { track.add(point(Double(i) * 5, north: Double(i) * 7, elevation: elevation(i))) }
        return track
    }

    @Test func aSteadyWalkMeasuresItsLength() {
        let track = walk(101)
        #expect(abs(track.distanceMeters - 700) < 2)
        #expect(track.points.count == 101)
    }

    @Test func driftJumpsAndPoorFixesDoNotCount() {
        var track = RouteTrack(figureID: "walk")
        track.add(point(0, north: 0))
        do { let kept = track.add(point(1, north: 1)); #expect(!kept) }                      // drift
        do { let kept = track.add(point(2, north: 500)); #expect(!kept) }                    // impossible jump
        do { let kept = track.add(point(3, north: 10, accuracy: 120)); #expect(!kept) }      // too uncertain
        do { let kept = track.add(point(4, north: 4), speed: 0.1); #expect(!kept) }          // standing still
        #expect(track.distanceMeters == 0)
    }

    @Test func movingWhilePausedAddsNothing() {
        var track = walk(11)
        let before = track.distanceMeters
        track.pause()
        do { let kept = track.add(point(60, north: 80)); #expect(!kept) }
        track.resume(at: 100)
        do { let kept = track.add(point(101, north: 300)); #expect(kept) }
        #expect(track.distanceMeters == before)
        do { let kept = track.add(point(106, north: 307)); #expect(kept) }
        #expect(track.distanceMeters > before)
    }

    @Test func paceIsPerKilometerAndStopsWhenYouDo() throws {
        let track = walk(21)
        let pace = try #require(track.currentPace(at: 101))
        #expect(abs(pace - 5.0 / 7 * 1000) < 5)
        #expect(track.currentPace(at: 130) == nil)
    }

    @Test func aHillCountsUpAndDown() throws {
        // Up 30 m over 50 points, down 30 m over the next 50.
        let track = walk(101) { 100 + (Double($0) <= 50 ? Double($0) * 0.6 : (100 - Double($0)) * 0.6) }
        let e = try #require(track.elevation)
        #expect(abs(e.gain - 30) < 3)
        #expect(abs(e.loss - 30) < 3)
    }

    @Test func heightNoiseIsNotAClimbAndLateHeightIsNotAMountain() throws {
        let noisy = try #require(walk(60) { 100 + ($0 % 2 == 0 ? 0.8 : -0.8) }.elevation)
        #expect(noisy.gain == 0)
        let late = try #require(walk(60) { $0 < 5 ? 0 : 200 }.elevation)
        #expect(late.gain == 0)
        #expect(walk(10).elevation == nil)
    }

    @Test func aLongRouteIsThinnedAndKeepsBothEnds() {
        let points = walk(1500).points
        let thin = LiveRoute.thinned(points)
        #expect(thin.count <= 401)
        #expect(thin.first == points.first)
        #expect(thin.last == points.last)
    }

    @Test func theMapHoldsStillUntilTheEdge() throws {
        let frame = try #require(LiveRoute.frame(around: [point(0, north: 0)]))
        #expect(LiveRoute.frame(around: [point(0, north: 0), point(9, north: 50)], current: frame) == frame)
        #expect(LiveRoute.frame(around: [point(0, north: 0), point(900, north: 900)], current: frame) != frame)
    }

    @Test func unitsReadNaturally() {
        #expect(DistanceUnit(locale: Locale(identifier: "en_US")) == .miles)
        #expect(DistanceUnit(locale: Locale(identifier: "de_DE")) == .kilometers)
        #expect(DistanceUnit.miles.height(30.48) == "100 ft")
        #expect(DistanceUnit.kilometers.pace(secondsPerKilometer: 600) == "10:00 /km")
        #expect(DistanceUnit.miles.pace(secondsPerKilometer: nil) == "–")
        #expect(DistanceUnit.miles.pace(secondsPerKilometer: 1e12) == "–")
    }

    @Test func historyWrittenBeforeRoutesStillLoads() throws {
        let old = #"[{"id":"a","activityID":"walk","startedAt":"2026-12-30T10:00:00Z","seconds":900,"completed":true}]"#
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let records = try decoder.decode([RunRecord].self, from: Data(old.utf8))
        #expect(records.first?.outdoor == nil)
        #expect(records.first?.heart == nil)
        #expect(records.first?.seconds == 900)
    }

    @Test func aStoppedAppKeepsTheWalk() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("routes-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: dir) }
        let store = RouteStorage(directory: dir)
        #expect(store.journal() == nil)
        let journal = OutdoorJournal(id: "w1", activityID: "walk", startedAt: Date(timeIntervalSince1970: 1_000_000),
                                     seconds: 500, track: walk(101))
        try store.save(journal: journal)
        let back = try #require(store.journal())
        #expect(back.id == "w1")
        #expect(back.track.points.count == 101)
        let record = try #require(back.record)
        #expect(abs((record.outdoor?.distanceMeters ?? 0) - 700) < 2)
        try store.save(route: back.track.points, id: record.id)
        store.clearJournal()
        #expect(store.journal() == nil)
        #expect(store.route(id: "w1")?.count == 101)
    }

    @Test func aFewSecondsAreNotAWalk() {
        let j = OutdoorJournal(id: "x", activityID: "walk", startedAt: Date(), seconds: 20, track: walk(3))
        #expect(j.record == nil)
    }

    @Test func onlyWalksRunsAndRidesGoOutdoors() {
        #expect(ActivityCatalog.all.filter(\.canGoOutdoors).map(\.id) == ["run", "walk", "cyc"])
    }

    @Test func eachWatchActivityIsSentUntilItArrives() throws {
        let records = ["a", "b", "c"].map {
            RunRecord(id: $0, activityID: "walk", startedAt: Date(timeIntervalSince1970: 0), seconds: 600, completed: true)
        }
        #expect(FinishedActivity.waiting(records, delivered: ["a"], sending: ["b"]).map(\.id) == ["c"])
        let sent = FinishedActivity(record: records[0], route: walk(5).points)
        #expect(try JSONDecoder().decode(FinishedActivity.self, from: JSONEncoder().encode(sent)) == sent)
    }

    @Test func heartRateStaysWithTheRecord() throws {
        let session = RunSession(activityID: "walk", duration: .fixed(seconds: 600), startedAt: Date(timeIntervalSince1970: 0))
        let record = try #require(RunRecord.make(from: session, now: Date(timeIntervalSince1970: 300), id: "h",
                                                 heart: HeartSummary(average: 118, highest: 141)))
        let back = try JSONDecoder().decode(RunRecord.self, from: JSONEncoder().encode(record))
        #expect(back.heart == HeartSummary(average: 118, highest: 141))
    }
}
