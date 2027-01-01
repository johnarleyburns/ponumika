import Foundation
import Testing
@testable import PonumikaCore

@Suite struct HistoryImportTests {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    private func record(_ id: String, _ offset: Double, activity: String = "walk", seconds: Int = 600) -> RunRecord {
        RunRecord(id: id, activityID: activity, startedAt: now.addingTimeInterval(offset), seconds: seconds,
                  completed: true, outdoor: OutdoorSummary(distanceMeters: 900, elevation: nil),
                  heart: HeartSummary(average: 110, highest: 130))
    }

    private func file(_ records: [RunRecord]) throws -> Data {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        return try encoder.encode(records)
    }

    @Test func anExportComesBackWhole() throws {
        let all = [record("a", -9000), record("b", -5000)]
        let result = try HistoryImport(data: file(all), existing: [], now: now)
        #expect(result.new == all)
        #expect(result.duplicates == 0)
    }

    @Test func whatHistoryHasIsLeftAlone() throws {
        let mine = [record("a", -9000, seconds: 700)]
        let result = try HistoryImport(data: file([record("a", -9000), record("b", -5000), record("b", -5000)]),
                                       existing: mine, now: now)
        #expect(result.new.map(\.id) == ["b"])
        #expect(result.duplicates == 2)
    }

    @Test func theSameMomentUnderAnotherIdIsNotAddedTwice() throws {
        let mine = [RunRecord(id: "x", activityID: "walk", startedAt: now.addingTimeInterval(-9000 + 0.4),
                              seconds: 600, completed: true)]
        let result = try HistoryImport(data: file([record("a", -9000), record("c", -9000, activity: "yoga")]),
                                       existing: mine, now: now)
        #expect(result.new.map(\.id) == ["c"])
    }

    @Test func impossibleSessionsAreCountedNotAdded() throws {
        let result = try HistoryImport(data: file([record("a", -9000), record("b", -5000, seconds: -5),
                                                   record("c", 9_000_000), record("d", -4000, seconds: 999_999)]),
                                       existing: [], now: now)
        #expect(result.new.map(\.id) == ["a"])
        #expect(result.rejected == 3)
    }

    @Test func oneDamagedEntryDoesNotHideTheRest() throws {
        let good = String(decoding: try file([record("a", -9000)]), as: UTF8.self)
        let mixed = Data((String(good.dropLast()) + #",{"id":"broken"}]"#).utf8)
        let result = try HistoryImport(data: mixed, existing: [], now: now)
        #expect(result.new.count == 1)
        #expect(result.rejected == 1)
    }

    @Test func anotherFileIsRefused() {
        for text in ["hello", #"{"a":1}"#, #"[{"name":"someone"}]"#] {
            #expect(throws: HistoryImport.Failure.notAHistoryFile) {
                try HistoryImport(data: Data(text.utf8), existing: [], now: now)
            }
        }
    }

    @Test func routesTravelWithTheirSessions() throws {
        let route = [RoutePoint(t: 0, lat: 1, lon: 2), RoutePoint(t: 5, lat: 1.001, lon: 2)]
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let data = try encoder.encode([HistoryExportEntry(record: record("a", -9000), route: route),
                                       HistoryExportEntry(record: record("b", -5000), route: nil),
                                       HistoryExportEntry(record: record("../c", -4000), route: route)])
        let result = try HistoryImport(data: data, existing: [], now: now)
        #expect(result.new.count == 3)
        #expect(result.routes == ["a": route])
        // The records alone, as an older build reads the same file.
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        #expect(try decoder.decode([RunRecord].self, from: data).map(\.id) == ["a", "b", "../c"])
    }
}
