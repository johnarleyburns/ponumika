import Foundation
import UserNotifications
import PonumikaCore

/// Local notifications for scheduled activities. Nothing leaves the phone: no
/// push server, no account. All pending reminders are replaced on each change.
enum ReminderScheduler {
    static func sync(events: [CalendarEvent]) async {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        if settings.authorizationStatus == .notDetermined {
            _ = try? await center.requestAuthorization(options: [.alert, .sound])
        }
        let status = await center.notificationSettings().authorizationStatus
        guard status == .authorized || status == .provisional else { return }

        center.removeAllPendingNotificationRequests()
        let now = Date()
        let c = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: now)
        guard let today = ISODay(year: c.year ?? 2026, month: c.month ?? 1, day: c.day ?? 1) else { return }
        let reminders = ReminderPlan.upcoming(events: events, today: today,
                                              nowMinute: (c.hour ?? 0) * 60 + (c.minute ?? 0))
        for r in reminders {
            let content = UNMutableNotificationContent()
            content.title = r.title
            content.body = "Time to start."
            content.sound = .default
            var when = DateComponents()
            when.year = r.day.year; when.month = r.day.month; when.day = r.day.day
            when.hour = r.minuteOfDay / 60; when.minute = r.minuteOfDay % 60
            let trigger = UNCalendarNotificationTrigger(dateMatching: when, repeats: false)
            try? await center.add(UNNotificationRequest(identifier: r.id, content: content, trigger: trigger))
        }
    }
}
