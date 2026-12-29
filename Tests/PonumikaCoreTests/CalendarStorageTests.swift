import Foundation
import Testing
@testable import PonumikaCore

@Suite struct CalendarStorageTests {
    private func tempURL() -> URL {
        FileManager.default.temporaryDirectory.appendingPathComponent("cal-\(UUID().uuidString).json")
    }

    private let sample = CalendarEvent(id: "e1", activityID: "yoga", title: "Evening", time: "18:00", minutes: 45,
                                       repeatRule: .weekly, weekdays: [1, 3],
                                       from: ISODay("2026-12-28"), skipped: [ISODay("2027-01-04")!])

    @Test func missingFileIsAnEmptySchedule() {
        #expect(CalendarStorage(url: tempURL()).load() == .events([]))
    }

    @Test func roundTrip() throws {
        let store = CalendarStorage(url: tempURL())
        try store.save([sample])
        #expect(store.load() == .events([sample]))
        try store.save([])
        #expect(store.load() == .events([]))
    }

    @Test func anUnreadableFileIsKeptNotDeleted() throws {
        let url = tempURL()
        try Data("not json".utf8).write(to: url)
        let store = CalendarStorage(url: url)
        guard case .recovered(let backup) = store.load() else {
            Issue.record("expected recovery"); return
        }
        #expect(FileManager.default.fileExists(atPath: backup.path))
        #expect(try Data(contentsOf: backup) == Data("not json".utf8))
        #expect(!FileManager.default.fileExists(atPath: url.path))
        // A second bad file gets its own backup.
        try Data("also bad".utf8).write(to: url)
        guard case .recovered(let second) = store.load() else { Issue.record("expected recovery"); return }
        #expect(second != backup)
        #expect(FileManager.default.fileExists(atPath: backup.path))
    }
}
