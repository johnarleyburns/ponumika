import Foundation
import PonumikaCore

extension CalendarEvent {
    /// "6:00 PM" or "18:00", as this device writes times. The stored time never changes.
    var clockText: String {
        guard let m = minuteOfDay else { return time }
        return Self.clockText(hour: m / 60, minute: m % 60)
    }

    static func clockText(hour: Int, minute: Int) -> String {
        // A fixed winter day, so no clock change gets in the way.
        let parts = DateComponents(year: 2026, month: 1, day: 5, hour: hour, minute: minute)
        guard let date = Calendar.current.date(from: parts) else { return "\(hour):\(minute)" }
        return date.formatted(date: .omitted, time: .shortened)
    }
}
