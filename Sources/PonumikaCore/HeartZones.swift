import Foundation

/// The prototype's five heart-rate zones: shares of the highest heart rate the person set.
public enum HeartZones {
    public static let names = ["Very light", "Light", "Moderate", "Hard", "Maximum"]
    /// The prototype's zone colours. Always shown with the zone's number, never alone.
    public static let colors = ["#7fd8ff", "#30d158", "#ffd60a", "#ff9f0a", "#ff453a"]
    public static let defaultMax = 190
    public static let maxRange = 100...230

    /// 1 to 5, or nil below half of the maximum.
    public static func zone(bpm: Int, max: Int) -> Int? {
        guard max > 0, bpm > 0 else { return nil }
        let tenths = bpm * 10 / max
        return tenths < 5 ? nil : min(5, tenths - 4)
    }

    /// Beats per minute for a zone, e.g. 133 to 152.
    public static func range(zone: Int, max: Int) -> ClosedRange<Int> {
        let z = Swift.min(5, Swift.max(1, zone))
        let low = Int((Double(max * (z + 4)) / 10).rounded(.up))
        let high = z == 5 ? max : Int((Double(max * (z + 5)) / 10).rounded(.up)) - 1
        return low...Swift.max(low, high)
    }
}

/// Adds up the time in each zone from readings that arrive now and then.
public struct ZoneClock: Equatable, Sendable {
    /// A reading stands for the time until the next one, but for no longer than this:
    /// a gap means the sensor lost contact.
    public static let longestGap: TimeInterval = 15
    public private(set) var seconds = [Double](repeating: 0, count: 5)
    private var last: (zone: Int?, at: Date)?

    public init() {}

    public static func == (a: ZoneClock, b: ZoneClock) -> Bool {
        a.seconds == b.seconds && a.last?.zone == b.last?.zone && a.last?.at == b.last?.at
    }

    public mutating func add(bpm: Int, at: Date, max: Int) {
        if let last, at > last.at, let z = last.zone {
            seconds[z - 1] += min(at.timeIntervalSince(last.at), Self.longestGap)
        }
        if let last, at <= last.at { return }
        last = (HeartZones.zone(bpm: bpm, max: max), at)
    }

    /// A pause: the time until the next reading belongs to no zone.
    public mutating func pause() { last = nil }

    public var whole: [Int] { seconds.map { Int($0.rounded()) } }
}
