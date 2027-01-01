// Ported from Cladiron (CadenceCore: RouteTrackBuilder, ElevationChange, LiveRoute,
// DistanceFormat). Same owner, GPL-3.0-or-later. See docs/AUDIT.md.
import Foundation

/// One position of a recorded route. `t` is seconds since the activity started.
public struct RoutePoint: Codable, Equatable, Sendable {
    public var t: TimeInterval
    public var lat: Double
    public var lon: Double
    /// Meters above sea level; 0 when the receiver had no height yet.
    public var elevation: Double
    /// Meters; how far off the position may be.
    public var accuracy: Double

    public init(t: TimeInterval, lat: Double, lon: Double, elevation: Double = 0, accuracy: Double = 5) {
        self.t = t; self.lat = lat; self.lon = lon; self.elevation = elevation; self.accuracy = accuracy
    }

    /// Haversine distance in meters.
    public func distance(to other: RoutePoint) -> Double {
        let r = 6_371_000.0
        let dLat = (other.lat - lat) * .pi / 180
        let dLon = (other.lon - lon) * .pi / 180
        let a = sin(dLat / 2) * sin(dLat / 2)
            + cos(lat * .pi / 180) * cos(other.lat * .pi / 180) * sin(dLon / 2) * sin(dLon / 2)
        return r * 2 * atan2(a.squareRoot(), (1 - a).squareRoot())
    }
}

/// Turns raw GPS updates into a route and a distance to trust: drift while standing
/// still, jumps between buildings and movement during a pause never count.
public struct RouteTrack: Codable, Equatable, Sendable {
    /// Points less certain than this are ignored (meters).
    public static let maximumInaccuracy = 50.0
    /// Shorter moves are treated as drift and wait for the next point (meters).
    public static let minimumStep = 3.0
    /// Below this measured speed the person is standing still (meters per second).
    public static let standingSpeed = 0.3

    public private(set) var points: [RoutePoint] = []
    public private(set) var distanceMeters: Double = 0
    public private(set) var isPaused = false
    private var startsNewStretch = true
    private var stretchStart: TimeInterval = 0
    private var cumulative: [Double] = []
    private let maximumSpeed: Double

    /// `figureID` picks the fastest believable speed: a bike may go faster than a walk.
    public init(figureID: String) {
        maximumSpeed = figureID == "cyc" ? 35 : 12.5
    }

    /// Adds an update. `speed` is the receiver's own measurement, or nil when it has
    /// none. Returns whether the point was kept.
    @discardableResult
    public mutating func add(_ p: RoutePoint, speed: Double? = nil) -> Bool {
        guard !isPaused, p.t >= 0, p.accuracy >= 0, p.accuracy <= Self.maximumInaccuracy,
              p.lat.isFinite, p.lon.isFinite, abs(p.lat) <= 90, abs(p.lon) <= 180 else { return false }
        guard let last = points.last else { return append(p, step: 0) }
        guard p.t > last.t else { return false }
        if startsNewStretch { return append(p, step: 0) }
        let step = last.distance(to: p)
        guard step / (p.t - last.t) <= maximumSpeed, step >= Self.minimumStep else { return false }
        if let speed, speed >= 0, speed < Self.standingSpeed, step < p.accuracy { return false }
        return append(p, step: step)
    }

    private mutating func append(_ p: RoutePoint, step: Double) -> Bool {
        points.append(p)
        distanceMeters += step
        cumulative.append(distanceMeters)
        startsNewStretch = false
        return true
    }

    public mutating func pause() { isPaused = true }

    public mutating func resume(at t: TimeInterval) {
        guard isPaused else { return }
        isPaused = false
        startsNewStretch = true
        stretchStart = max(0, t)
    }

    /// Seconds per kilometer over the last half minute of movement; nil until there is
    /// enough to be steady, or once the person has stopped.
    public func currentPace(at t: TimeInterval, window: TimeInterval = 30) -> Double? {
        guard !isPaused, let last = points.last, t - last.t < 10 else { return nil }
        let from = max(last.t - window, stretchStart)
        guard let first = points.firstIndex(where: { $0.t >= from }), first < points.count - 1 else { return nil }
        let meters = distanceMeters - cumulative[first], seconds = last.t - points[first].t
        guard meters >= 15, seconds >= 5 else { return nil }
        return seconds / (meters / 1000)
    }

    /// Climb and descent so far; nil when no point has a height.
    public var elevation: ElevationChange? { ElevationChange.along(points) }
}

/// Meters climbed and descended along a route.
public struct ElevationChange: Codable, Equatable, Sendable {
    public var gain: Double
    public var loss: Double

    public init(gain: Double, loss: Double) { self.gain = gain; self.loss = loss }

    public static func along(_ route: [RoutePoint]) -> ElevationChange? {
        // GPS finds the height after the position and says 0 until then: such points
        // take the nearest known height instead of adding a mountain.
        guard var known = route.first(where: { $0.elevation != 0 })?.elevation else { return nil }
        let heights = route.map { p -> Double in
            if p.elevation != 0 { known = p.elevation }
            return known
        }
        let smooth = smoothed(heights)
        return ElevationChange(gain: climb(smooth), loss: climb(smooth.map { -$0 }))
    }

    /// GPS height is noisy; a short moving average removes most of it.
    static func smoothed(_ values: [Double], radius: Int = 4) -> [Double] {
        guard values.count > 2 else { return values }
        var prefix = [0.0]
        for v in values { prefix.append(prefix[prefix.count - 1] + v) }
        return values.indices.map { i in
            let low = max(0, i - radius), high = min(values.count - 1, i + radius)
            return (prefix[high + 1] - prefix[low]) / Double(high - low + 1)
        }
    }

    /// Climbing counts only once it exceeds the noise.
    static func climb(_ values: [Double], threshold: Double = 2) -> Double {
        guard var low = values.first else { return 0 }
        var high = low, total = 0.0
        for v in values {
            if v > high {
                high = v
            } else if high - v >= threshold {
                if high - low >= threshold { total += high - low }
                low = v
                high = v
            } else if v < low {
                low = v
                high = v
            }
        }
        if high - low >= threshold { total += high - low }
        return total
    }
}

/// A route light enough to redraw often, however long the walk is.
public enum LiveRoute {
    public static func thinned(_ points: [RoutePoint], limit: Int = 400) -> [RoutePoint] {
        guard points.count > limit, limit > 1 else { return points }
        // The stride only changes when the route doubles, so the line stays still.
        var step = 1
        while points.count / step >= limit { step *= 2 }
        var kept = stride(from: 0, to: points.count, by: step).map { points[$0] }
        if (points.count - 1) % step != 0 { kept.append(points[points.count - 1]) }
        return kept
    }

    /// The part of the map on screen, in degrees.
    public struct Frame: Equatable, Sendable {
        public let latitude: Double
        public let longitude: Double
        public let latitudeSpan: Double
        public let longitudeSpan: Double

        func comfortablyContains(_ p: RoutePoint) -> Bool {
            abs(p.lat - latitude) <= latitudeSpan * 0.42 && abs(p.lon - longitude) <= longitudeSpan * 0.42
        }
    }

    /// A frame around the whole route. The current one is kept until the walker nears
    /// its edge, so the map holds still instead of drifting.
    public static func frame(around points: [RoutePoint], current: Frame? = nil) -> Frame? {
        guard let last = points.last else { return current }
        if let current, current.comfortablyContains(last) { return current }
        var south = last.lat, north = last.lat, west = last.lon, east = last.lon
        for p in points {
            south = min(south, p.lat); north = max(north, p.lat)
            west = min(west, p.lon); east = max(east, p.lon)
        }
        let latitude = (south + north) / 2
        let shrink = max(0.05, cos(latitude * .pi / 180))
        // At least about 600 m across, with room to grow into.
        return Frame(latitude: latitude, longitude: (west + east) / 2,
                     latitudeSpan: max((north - south) * 1.6, 0.0055),
                     longitudeSpan: max((east - west) * 1.6, 0.0055 / shrink))
    }
}

/// Miles and feet, or kilometers and meters.
public enum DistanceUnit: String, Codable, CaseIterable, Sendable {
    case miles, kilometers

    public init(locale: Locale) {
        self = locale.measurementSystem == .metric ? .kilometers : .miles
    }

    public var meters: Double { self == .miles ? 1_609.344 : 1_000 }
    public var short: String { self == .miles ? "mi" : "km" }

    /// "1.25 mi"
    public func distance(_ m: Double) -> String { Self.fixed(max(0, m) / meters, 2) + " " + short }

    /// "18:20 /mi"; a dash when there is no believable pace.
    public func pace(secondsPerKilometer s: Double?) -> String {
        guard let s, s.isFinite, s > 0 else { return "–" }
        let v = s * meters / 1_000
        guard v < 100 * 60 else { return "–" }
        return ClockText.text(seconds: Int(v)) + " /" + short
    }

    /// "45 ft"
    public func height(_ m: Double) -> String {
        self == .miles ? "\(Int((m / 0.3048).rounded())) ft" : "\(Int(m.rounded())) m"
    }

    private static func fixed(_ v: Double, _ digits: Int) -> String {
        v.formatted(.number.precision(.fractionLength(digits)))
    }
}

/// What an outdoor activity adds to its history record.
public struct OutdoorSummary: Codable, Equatable, Sendable {
    public let distanceMeters: Double
    public let elevation: ElevationChange?

    public init(distanceMeters: Double, elevation: ElevationChange?) {
        self.distanceMeters = distanceMeters
        self.elevation = elevation
    }

    public init(track: RouteTrack) {
        self.init(distanceMeters: track.distanceMeters, elevation: track.elevation)
    }

    /// Average over the time spent moving, in seconds per kilometer.
    public func averagePace(seconds: Int) -> Double? {
        distanceMeters >= 15 ? Double(seconds) / (distanceMeters / 1_000) : nil
    }
}

/// An outdoor activity in progress, written every few seconds so that a crash or an
/// empty battery loses seconds and not the walk.
public struct OutdoorJournal: Codable, Equatable, Sendable {
    public let id: String
    public let activityID: String
    public let startedAt: Date
    public let seconds: Int
    public let track: RouteTrack
    /// When this copy was written. Absent in journals from build 60.
    public let savedAt: Date?
    public let heart: HeartSummary?

    public init(id: String, activityID: String, startedAt: Date, seconds: Int, track: RouteTrack,
                savedAt: Date? = nil, heart: HeartSummary? = nil) {
        self.id = id; self.activityID = activityID; self.startedAt = startedAt
        self.seconds = seconds; self.track = track; self.savedAt = savedAt; self.heart = heart
    }

    /// The history record this becomes when the app was stopped mid-walk.
    public var record: RunRecord? {
        guard seconds >= RunRecord.minimumSeconds else { return nil }
        return RunRecord(id: id, activityID: activityID, startedAt: startedAt, seconds: seconds,
                         completed: false, outdoor: OutdoorSummary(track: track), heart: heart)
    }
}

/// A finished Watch activity on its way to the iPhone.
public struct FinishedActivity: Codable, Equatable, Sendable {
    public let record: RunRecord
    public let route: [RoutePoint]?

    public init(record: RunRecord, route: [RoutePoint]?) { self.record = record; self.route = route }

    /// Records the iPhone has not confirmed and that are not already on their way.
    public static func waiting(_ records: [RunRecord], delivered: Set<String>, sending: Set<String>) -> [RunRecord] {
        records.filter { !delivered.contains($0.id) && !sending.contains($0.id) }
    }
}

/// Routes as one file per history record. Nothing here deletes a finished route.
public struct RouteStorage: Sendable {
    public let directory: URL
    public init(directory: URL) { self.directory = directory }

    private var journalURL: URL { directory.appendingPathComponent("in-progress.json") }
    private func url(_ id: String) -> URL { directory.appendingPathComponent("route-\(id).json") }

    public func save(route: [RoutePoint], id: String) throws {
        try write(route, to: url(id))
    }

    public func route(id: String) -> [RoutePoint]? {
        (try? Data(contentsOf: url(id))).flatMap { try? JSONDecoder().decode([RoutePoint].self, from: $0) }
    }

    public func save(journal: OutdoorJournal) throws { try write(journal, to: journalURL) }

    public func journal() -> OutdoorJournal? {
        (try? Data(contentsOf: journalURL)).flatMap { try? JSONDecoder().decode(OutdoorJournal.self, from: $0) }
    }

    /// Only after the activity it describes is in history, or was too short to keep.
    public func clearJournal() { try? FileManager.default.removeItem(at: journalURL) }

    private func write(_ value: some Encodable, to url: URL) throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try JSONEncoder().encode(value).write(to: url, options: .atomic)
    }
}

public extension CatalogEntry {
    /// Walks, runs and rides (and your own activities that look like one) can be
    /// recorded outdoors with GPS.
    var canGoOutdoors: Bool { ["walk", "run", "cyc"].contains(figureID) }
}
