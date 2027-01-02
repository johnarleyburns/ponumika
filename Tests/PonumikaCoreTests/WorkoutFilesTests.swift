import Foundation
import Testing
@testable import PonumikaCore

@Suite struct WorkoutFilesTests {
    private let start = Date(timeIntervalSince1970: 1_798_800_000)
    private var route: [RoutePoint] {
        (0..<60).map { RoutePoint(t: Double($0) * 10, lat: 29.76 + Double($0) * 0.0002, lon: -95.36, elevation: 15 + Double($0) * 0.5) }
    }
    private var walk: RunRecord {
        RunRecord(id: "w", activityID: "walk", startedAt: start, seconds: 580, completed: true,
                  outdoor: OutdoorSummary(distanceMeters: 1_300, elevation: ElevationChange(gain: 30, loss: 2)), heart: HeartSummary(average: 112, highest: 131))
    }
    private var strength: RunRecord {
        RunRecord(id: "s", activityID: "str", startedAt: start, seconds: 1_500, completed: true,
                  strength: [LoggedExercise(exerciseID: "a", name: "Dumbbell Row", sets: [LoggedSet(reps: 10, weight: 45), LoggedSet(reps: 8, weight: 50)]),
                             LoggedExercise(exerciseID: "b", name: "Plank", sets: [LoggedSet(reps: 40, weight: 0)], isTimed: true)])
    }

    @Test func fitOutAndBack() throws {
        let data = try #require(FitFile.data(for: walk, name: "Walking", route: route))
        if let folder = ProcessInfo.processInfo.environment["FIT_OUT"] { // to check with Garmin's own reader
            try data.write(to: URL(fileURLWithPath: folder + "/walk.fit"))
            try FitFile.data(for: strength, name: "Strength")?.write(to: URL(fileURLWithPath: folder + "/strength.fit"))
        }
        let w = try #require(WorkoutFiles.workouts(in: data)?.first)
        #expect(w.activityID == "walk")
        #expect(w.start == start)
        #expect(w.seconds == 580)
        #expect(w.meters == 1_300)
        #expect(w.climb == ElevationChange(gain: 30, loss: 2))
        #expect(w.averageHeart == 112 && w.highestHeart == 131)
        #expect(w.route.count == 60)
        #expect(abs(w.route[59].lat - route[59].lat) < 0.000_001)
        #expect(abs(w.route[59].elevation - route[59].elevation) < 0.21)
    }

    @Test func damagedFitIsRefused() throws {
        var data = try #require(FitFile.data(for: strength, name: "Strength"))
        #expect(FitFile.workouts(in: data)?.first?.activityID == "str")
        #expect(FitFile.workouts(in: data.prefix(60)) == nil)
        data[40] ^= 0xFF
        #expect(FitFile.workouts(in: data) == nil)
        #expect(FitFile.data(for: RunRecord(id: "c", activityID: "clean", startedAt: start, seconds: 900, completed: true), name: "Cleaning") == nil)
    }

    @Test func everySportComesBack() {
        for (id, s) in FitFile.sports { #expect(FitFile.activityID(sport: Int(s.sport), sub: Int(s.sub)) == id) }
        #expect(FitFile.activityID(sport: 10, sub: 0) == nil)
        #expect(FitFile.activityID(sport: 1, sub: 3) == "run")
    }

    @Test func gpx() throws {
        let xml = """
        <?xml version="1.0"?><gpx xmlns="http://www.topografix.com/GPX/1/1" xmlns:gpxtpx="x"><trk><name>Morning</name><type>running</type><trkseg>
        <trkpt lat="29.760" lon="-95.36"><ele>10</ele><time>2026-12-31T12:00:00Z</time><extensions><gpxtpx:TrackPointExtension><gpxtpx:hr>120</gpxtpx:hr></gpxtpx:TrackPointExtension></extensions></trkpt>
        <trkpt lat="29.770" lon="-95.36"><ele>12</ele><time>2026-12-31T12:06:00.500Z</time><extensions><gpxtpx:TrackPointExtension><gpxtpx:hr>140</gpxtpx:hr></gpxtpx:TrackPointExtension></extensions></trkpt>
        </trkseg></trk></gpx>
        """
        let w = try #require(WorkoutFiles.workouts(in: Data(xml.utf8))?.first)
        #expect(w.activityID == "run")
        #expect(w.seconds == 361 || w.seconds == 360)
        #expect(abs((w.meters ?? 0) - 1_112) < 3)
        #expect(w.averageHeart == 130 && w.highestHeart == 140)
        #expect(w.route.count == 2)
    }

    @Test func tcx() throws {
        func lap(_ t: String, _ s: Int, _ m: Int, _ h: Int) -> String {
            "<Lap StartTime=\"\(t)\"><TotalTimeSeconds>\(s)</TotalTimeSeconds><DistanceMeters>\(m)</DistanceMeters><AverageHeartRateBpm><Value>\(h)</Value></AverageHeartRateBpm><MaximumHeartRateBpm><Value>\(h + 10)</Value></MaximumHeartRateBpm><Track><Trackpoint><Time>\(t)</Time><DistanceMeters>5</DistanceMeters></Trackpoint></Track></Lap>"
        }
        let xml = "<TrainingCenterDatabase><Activities><Activity Sport=\"Biking\"><Id>x</Id>\(lap("2026-12-31T12:00:00Z", 600, 4_000, 120))\(lap("2026-12-31T12:10:00Z", 300, 2_000, 150))</Activity></Activities></TrainingCenterDatabase>"
        let w = try #require(WorkoutFiles.workouts(in: Data(xml.utf8))?.first)
        #expect(w.activityID == "cyc" && w.seconds == 900 && w.meters == 6_000)
        #expect(w.averageHeart == 130 && w.highestHeart == 160)
        #expect(WorkoutFiles.workouts(in: Data("<html><body/></html>".utf8)) == nil)
        #expect(WorkoutFiles.workouts(in: Data("hello".utf8)) == nil)
    }

    @Test func importOnlyAddsWhatIsNew() throws {
        let data = try #require(FitFile.data(for: walk, name: "Walking", route: route))
        let w = try #require(WorkoutFiles.workouts(in: data))
        let now = start.addingTimeInterval(86_400)
        // The same walk, recorded here a minute later.
        let mine = RunRecord(id: "m", activityID: "walk", startedAt: start.addingTimeInterval(60), seconds: 500, completed: true)
        let twice = HistoryImport(workouts: w, existing: [mine], now: now)
        #expect(twice.new.isEmpty && twice.duplicates == 1)
        let item = HistoryImport(workouts: w + w, unreadable: 1, existing: [], now: now)
        #expect(item.new.count == 1 && item.duplicates == 1 && item.rejected == 1)
        #expect(item.routes[item.new[0].id]?.count == 60)
        #expect(HistoryImport(workouts: w, existing: item.new, now: now).new.isEmpty)
    }

    @Test func csv() {
        let text = HistoryCSV.text([walk, strength], name: { $0 == "walk" ? "Walking, outside" : "=Strength" })
        let lines = text.split(separator: "\n")
        #expect(lines.count == 3)
        #expect(lines[1].contains("\"Walking, outside\",9.67,1.3,30,112,131,"))
        #expect(lines[2].contains("'=Strength,25,,,,,\"Dumbbell Row: 10 x 45 lb, 8 x 50 lb; Plank: 40 s\""))
    }
}
