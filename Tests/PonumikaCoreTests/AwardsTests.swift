import Foundation
import Testing
@testable import PonumikaCore

@Suite struct AwardsTests {
    private var calendar: Calendar { var c = Calendar(identifier: .gregorian); c.timeZone = TimeZone(identifier: "UTC")!; return c }
    private let noon = Date(timeIntervalSince1970: 1_798_804_800)

    private func run(_ id: String, _ activity: String, day: Int, minutes: Int = 30) -> RunRecord {
        RunRecord(id: id, activityID: activity, startedAt: noon.addingTimeInterval(Double(day) * 86_400), seconds: minutes * 60, completed: true)
    }

    @Test func ladder() throws {
        let records = (0..<5).map { run("\($0)", "walk", day: $0, minutes: 20) } + [run("y", "yoga", day: 0)]
        let list = Awards.ladder(activityID: "walk", name: "Walking", records: records)
        #expect(list.count == 10)
        #expect(list.filter(\.isEarned).map(\.id) == ["walk:s1", "walk:s5", "walk:h1"])
        #expect(Awards.next(list)?.id == "walk:s10")
        #expect(list[0].title == "First Walking session")
        #expect(list[5].title == "1 hour of Walking")
    }

    @Test func overall() {
        let records = [run("a", "walk", day: 0), run("b", "walk", day: 0), run("c", "yoga", day: 1), run("d", "med", day: 2), run("e", "med", day: 5)]
        let earned = Awards.overall(records: records, calendar: calendar).filter(\.isEarned).map(\.id)
        #expect(earned == ["g:streak3", "g:var3"])
        #expect(Awards.overall(records: [], calendar: calendar).allSatisfy { !$0.isEarned && $0.progress == 0 })
    }

    @Test func onlyWhatTheLastOneEarned() {
        let first = [run("a", "walk", day: 0)]
        #expect(Awards.justEarned(records: first, name: { _ in "Walking" }, calendar: calendar).map(\.id) == ["walk:s1"])
        #expect(Awards.justEarned(records: first + [run("b", "walk", day: 1, minutes: 10)], name: { _ in "Walking" }, calendar: calendar).isEmpty)
        #expect(Awards.justEarned(records: [], name: { _ in nil }).isEmpty)
    }

    @Test func listening() throws {
        let today = try #require(ISODay("2027-01-01"))
        var log = ListeningLog()
        log.add(10, of: .book, on: today)
        log.add(10, of: .book, on: today)
        log.add(30, of: .music, on: today.adding(days: -6))
        log.add(99, of: .read, on: today.adding(days: -7))
        #expect(log.seconds(on: today) == 20)
        #expect(log.week(ending: today).map(\.kind) == [.music, .book])
        #expect(try JSONDecoder().decode(ListeningLog.self, from: JSONEncoder().encode(log)) == log)
    }
}
