import Foundation
import Testing
@testable import PonumikaCore

@Suite struct RunJournalTests {
    private func journal() -> RunJournal {
        RunJournal(url: FileManager.default.temporaryDirectory
            .appendingPathComponent("journal-\(UUID().uuidString)", isDirectory: true).appendingPathComponent("in-progress.json"))
    }

    private let record = RunRecord(id: "a", activityID: "str", startedAt: Date(timeIntervalSinceReferenceDate: 1_000), seconds: 30,
                                   completed: false,
                                   strength: [LoggedExercise(exerciseID: "x", name: "X", sets: [LoggedSet(reps: 8, weight: 45)])])

    @Test func aSessionCutShortIsRecoveredOnce() throws {
        let j = journal()
        try j.save(record)
        var added: [RunRecord] = []
        j.recover { added.append($0); return true }
        j.recover { added.append($0); return true }
        #expect(added == [record])
    }

    @Test func theCopyStaysUntilHistoryHasIt() throws {
        let j = journal()
        try j.save(record)
        j.recover { _ in false }
        #expect(j.record() == record)
        j.clear()
        #expect(j.record() == nil)
    }
}
