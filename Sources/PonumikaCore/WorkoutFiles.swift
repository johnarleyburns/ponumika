import Foundation
#if canImport(FoundationXML)
import FoundationXML // tests on Linux
#endif

/// A workout read from another app's file.
public struct ImportedWorkout: Equatable, Sendable {
    /// Nil when the file does not say, or it is nothing Ponumika has.
    public let activityID: String?
    public let start: Date
    public let seconds: Int
    public let meters: Double?
    public let climb: ElevationChange?
    public let averageHeart: Int?
    public let highestHeart: Int?
    public let route: [RoutePoint]

    /// Always the same id for the same workout, so reading a file twice adds nothing.
    var id: String { "import-\(activityID ?? "x")-\(Int(start.timeIntervalSince1970))" }

    var record: RunRecord? {
        guard let activityID else { return nil }
        let heart = averageHeart.flatMap { a in a > 0 ? HeartSummary(average: a, highest: max(a, highestHeart ?? a)) : nil }
        let outdoor = (meters ?? 0) > 0 ? OutdoorSummary(distanceMeters: meters ?? 0, elevation: climb) : nil
        return RunRecord(id: id, activityID: activityID, startedAt: start, seconds: seconds, completed: true, outdoor: outdoor, heart: heart)
    }
}

/// GPX and TCX files, as Strava, Garmin and most watches export them.
public enum WorkoutFiles {
    /// By what is in the file, not by its name. Nil when it cannot be read.
    public static func workouts(in data: Data) -> [ImportedWorkout]? {
        if let fit = FitFile.workouts(in: data) { return fit }
        let parser = XMLParser(data: data)
        let reader = Reader()
        parser.delegate = reader
        guard parser.parse(), reader.isKnown else { return nil }
        return reader.found
    }

    static func activityID(named text: String) -> String? {
        let t = text.lowercased()
        // Strava writes numbers in older GPX files.
        if let n = ["9": "run", "1": "cyc", "10": "walk", "4": "walk"][t] { return n }
        for (words, id) in [(["run", "jog"], "run"), (["cycl", "bik", "ride"], "cyc"), (["walk", "hik"], "walk"), (["row"], "row"),
                            (["swim"], "swim"), (["elliptical"], "ell"), (["stair"], "stairs"), (["box"], "box"), (["danc"], "dance"),
                            (["yoga"], "yoga"), (["strength", "weight"], "str"), (["meditat"], "med")] where words.contains(where: t.contains) {
            return id
        }
        return nil
    }

    private final class Reader: NSObject, XMLParserDelegate {
        var found: [ImportedWorkout] = []
        var isKnown = false
        private var path: [String] = []
        private var text = ""
        private var kind = "", heart: [Int] = []
        private var points: [(time: Date, lat: Double, lon: Double, height: Double)] = []
        private var times: [Date] = []
        private var lat: Double?, lon: Double?, height = 0.0, time: Date?
        private var lapSeconds = 0.0, lapMeters = 0.0, lapHearts: [(average: Int, seconds: Double)] = [], highest = 0
        private var lapStart: Date?, oneLap = 0.0, oneHeart: Int?
        private let plain = ISO8601DateFormatter()
        private let fine: ISO8601DateFormatter = {
            let f = ISO8601DateFormatter()
            f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            return f
        }()

        private func date(_ s: String) -> Date? { plain.date(from: s) ?? fine.date(from: s) }

        func parser(_ parser: XMLParser, didStartElement name: String, namespaceURI: String?, qualifiedName: String?,
                    attributes: [String: String]) {
            let n = String(name.split(separator: ":").last ?? "")
            path.append(n)
            text = ""
            switch n {
            case "gpx", "TrainingCenterDatabase": isKnown = true
            case "trk", "Activity":
                kind = attributes["Sport"] ?? ""
                heart = []; points = []; times = []; lapSeconds = 0; lapMeters = 0; lapHearts = []; highest = 0; lapStart = nil
            case "trkpt", "Trackpoint":
                lat = attributes["lat"].flatMap(Double.init); lon = attributes["lon"].flatMap(Double.init); height = 0; time = nil
            case "Lap":
                if lapStart == nil { lapStart = attributes["StartTime"].flatMap(date) }
                oneLap = 0; oneHeart = nil
            default: break
            }
        }

        func parser(_ parser: XMLParser, foundCharacters string: String) { text += string }

        func parser(_ parser: XMLParser, didEndElement name: String, namespaceURI: String?, qualifiedName: String?) {
            let n = path.popLast() ?? ""
            let parent = path.last ?? ""
            let value = text.trimmingCharacters(in: .whitespacesAndNewlines)
            text = ""
            switch (parent, n) {
            case ("trk", "type"): kind = value
            case ("trkpt", "time"), ("Trackpoint", "Time"): time = date(value)
            case ("trkpt", "ele"), ("Trackpoint", "AltitudeMeters"): height = Double(value) ?? 0
            case ("Position", "LatitudeDegrees"): lat = Double(value)
            case ("Position", "LongitudeDegrees"): lon = Double(value)
            case ("TrackPointExtension", "hr"), ("HeartRateBpm", "Value"): if let h = Int(value), h > 0 { heart.append(h) }
            case ("Lap", "TotalTimeSeconds"): oneLap = Double(value) ?? 0
            case ("Lap", "DistanceMeters"): lapMeters += Double(value) ?? 0
            case ("AverageHeartRateBpm", "Value"): oneHeart = Int(value)
            case ("MaximumHeartRateBpm", "Value"): highest = max(highest, Int(value) ?? 0)
            case (_, "Lap"):
                lapSeconds += oneLap
                if let h = oneHeart, h > 0 { lapHearts.append((h, oneLap)) }
            case (_, "trkpt"), (_, "Trackpoint"):
                guard let time else { break }
                times.append(time)
                if let lat, let lon { points.append((time, lat, lon, height)) }
            case (_, "trk"), (_, "Activity"): finish()
            default: break
            }
        }

        private func finish() {
            guard let start = lapStart ?? times.first else { return }
            let seconds = lapSeconds > 0 ? lapSeconds : (times.last ?? start).timeIntervalSince(start)
            let route = points.filter { $0.time >= start }.map {
                RoutePoint(t: $0.time.timeIntervalSince(start), lat: $0.lat, lon: $0.lon, elevation: $0.height)
            }
            let along = zip(route, route.dropFirst()).reduce(0) { $0 + $1.0.distance(to: $1.1) }
            let weighed = lapHearts.reduce(0) { $0 + $1.seconds }
            let average = weighed > 0 ? Int((lapHearts.reduce(0) { $0 + Double($1.average) * $1.seconds } / weighed).rounded())
                : heart.isEmpty ? nil : heart.reduce(0, +) / heart.count
            found.append(ImportedWorkout(activityID: WorkoutFiles.activityID(named: kind), start: start, seconds: Int(seconds.rounded()),
                                         meters: lapMeters > 0 ? lapMeters : along > 0 ? along : nil, climb: ElevationChange.along(route),
                                         averageHeart: average, highestHeart: max(highest, heart.max() ?? 0), route: route))
        }
    }
}

public extension HistoryImport {
    /// Workouts from other apps. One that starts within two minutes of something already in
    /// history is the same workout, recorded twice.
    init(workouts: [ImportedWorkout], unreadable: Int = 0, existing: [RunRecord], now: Date) {
        var starts = existing.map(\.startedAt)
        var new: [RunRecord] = [], routes: [String: [RoutePoint]] = [:]
        var duplicates = 0, rejected = unreadable
        for w in workouts {
            guard let r = w.record, r.isWorthKeeping, r.seconds <= 48 * 3600, r.startedAt <= now.addingTimeInterval(24 * 3600) else { rejected += 1; continue }
            guard !starts.contains(where: { abs($0.timeIntervalSince(r.startedAt)) <= 120 }) else { duplicates += 1; continue }
            starts.append(r.startedAt)
            new.append(r)
            if w.route.count > 1, w.route.allSatisfy({ abs($0.lat) <= 90 && abs($0.lon) <= 180 }) { routes[r.id] = w.route }
        }
        self.init(new: new.sorted { $0.startedAt < $1.startedAt }, routes: routes, duplicates: duplicates, rejected: rejected)
    }
}

/// History as a table for a spreadsheet.
public enum HistoryCSV {
    public static func text(_ records: [RunRecord], name: (String) -> String) -> String {
        func cell(_ s: String) -> String {
            // A leading = + - @ would be run as a formula by a spreadsheet.
            let safe = s.first.map { "=+-@".contains($0) } == true ? "'" + s : s
            return safe.contains(where: { ",\"\n\r".contains($0) }) ? "\"" + safe.replacingOccurrences(of: "\"", with: "\"\"") + "\"" : safe
        }
        let day = ISO8601DateFormatter()
        var lines = ["Start,Activity,Minutes,Distance km,Climb m,Average heart rate,Highest heart rate,Sets"]
        for r in records.sorted(by: { $0.startedAt < $1.startedAt }) {
            let sets = (r.strength ?? []).map { e in
                e.name + ": " + e.sets.map { e.isTimed ? "\($0.reps) s" : "\($0.reps) x \(Self.short($0.weight)) lb" }.joined(separator: ", ")
            }.joined(separator: "; ")
            lines.append([day.string(from: r.startedAt), name(r.activityID), short(Double(r.seconds) / 60),
                          r.outdoor.map { short($0.distanceMeters / 1000) } ?? "", r.outdoor?.elevation.map { short($0.gain) } ?? "",
                          r.heart.map { "\($0.average)" } ?? "", r.heart.map { "\($0.highest)" } ?? "", sets].map(cell).joined(separator: ","))
        }
        return lines.joined(separator: "\n") + "\n"
    }

    /// Two decimals at most, always with a point.
    private static func short(_ v: Double) -> String {
        let n = Int((abs(v) * 100).rounded())
        let tail = n % 100 == 0 ? "" : "." + (n % 100 < 10 ? "0" : "") + "\(n % 100 % 10 == 0 ? n % 100 / 10 : n % 100)"
        return (v < 0 && n > 0 ? "-" : "") + "\(n / 100)" + tail
    }
}
