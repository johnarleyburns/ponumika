import Foundation

/// Live heart-rate readings from one sensor, added up over an activity.
public struct HeartTally: Sendable {
    /// A reading older than this is not shown as the current one.
    public static let fresh: TimeInterval = 30
    private var latest: (bpm: Int, at: Date)?
    private var sum = 0
    private var count = 0
    private var highest = 0
    private var zones = ZoneClock()
    public private(set) var isPaused = false

    public init() {}

    /// Readings that cannot be a heart rate, or that arrive twice or out of order, are ignored.
    public mutating func add(bpm: Int, at: Date, max: Int) {
        guard (25...250).contains(bpm), latest.map({ at > $0.at }) ?? true else { return }
        latest = (bpm, at)
        guard !isPaused else { return }
        sum += bpm
        count += 1
        highest = Swift.max(highest, bpm)
        zones.add(bpm: bpm, at: at, max: max)
    }

    /// While paused the number still shows, but nothing is added up.
    public mutating func setPaused(_ paused: Bool) {
        isPaused = paused
        if paused { zones.pause() }
    }

    public func bpm(at now: Date) -> Int? {
        guard let latest, now.timeIntervalSince(latest.at) < Self.fresh else { return nil }
        return latest.bpm
    }

    public var summary: HeartSummary? {
        guard count > 0 else { return nil }
        return HeartSummary(average: Int((Double(sum) / Double(count)).rounded()), highest: highest, zones: zones.whole)
    }
}

/// The Bluetooth standard's "Heart Rate Measurement" (0x2A37), which chest straps send.
public enum HeartRateMeasurement {
    /// Beats per minute, or nil when the data is damaged or the strap has no skin contact.
    public static func bpm(_ data: Data) -> Int? {
        let b = [UInt8](data)
        guard b.count >= 2 else { return nil }
        // Bits 1 and 2: the strap can tell whether it touches skin, and whether it does.
        if b[0] & 0b100 != 0, b[0] & 0b010 == 0 { return nil }
        let value: Int
        if b[0] & 1 == 0 {
            value = Int(b[1])
        } else {
            guard b.count >= 3 else { return nil }
            value = Int(b[1]) | Int(b[2]) << 8
        }
        return value > 0 ? value : nil
    }
}
