import Foundation
import Testing
@testable import PonumikaYoga

@Suite struct YogaLibraryTests {
    @Test func theBundledDatabaseLoads() throws {
        let lib = try YogaLibrary.bundled()
        #expect(lib.poseCount > 300)
        #expect(lib.routines.count >= 8)
        #expect(lib.routines.allSatisfy { !$0.title.isEmpty })
    }

    @Test func allPosesListsEveryPoseAToZ() throws {
        let lib = try YogaLibrary.bundled()
        let names = lib.allPoses.map(\.name)
        #expect(names.count == lib.poseCount)
        #expect(names == names.sorted())
    }

    @Test func everyRoutineBecomesAContinuousTimedList() throws {
        let lib = try YogaLibrary.bundled()
        for r in lib.routines {
            let steps = lib.steps(forRoutine: r.id)
            #expect(!steps.isEmpty, "\(r.id)")
            #expect(steps.first?.startSecond == 0, "\(r.id)")
            for (a, b) in zip(steps, steps.dropFirst()) { #expect(a.endSecond == b.startSecond, "\(r.id)") }
            #expect(steps.allSatisfy { $0.holdSeconds >= 1 && !$0.pose.name.isEmpty }, "\(r.id)")
        }
    }

    @Test func stepLookupFollowsTheClock() throws {
        let lib = try YogaLibrary.bundled()
        let steps = lib.steps(forRoutine: try #require(lib.routines.first).id)
        #expect(YogaLibrary.step(at: 0, in: steps)?.startSecond == 0)
        #expect(YogaLibrary.step(at: -9, in: steps)?.startSecond == 0)
        let second = steps[1]
        #expect(YogaLibrary.step(at: second.startSecond, in: steps)?.pose.id == second.pose.id)
        #expect(YogaLibrary.step(at: second.startSecond - 1, in: steps)?.pose.id == steps[0].pose.id)
        #expect(YogaLibrary.step(at: 9_999_999, in: steps)?.endSecond == YogaLibrary.totalSeconds(steps))
        #expect(YogaLibrary.step(at: 0, in: []) == nil)
        #expect(lib.steps(forRoutine: "nope").isEmpty)
    }

    @Test func flowsAreWrittenOutOncePerRound() throws {
        let json = """
        {"poses":{"a":{"poseId":"a","source":{"name":"A","defaultHoldSec":10}},
                  "b":{"poseId":"b","source":{"name":"B","defaultHoldSec":20}}},
         "flows":{"f":{"flowId":"f","title":"F","steps":[{"poseId":"a","holdSec":5},{"poseId":"b"},{"poseId":"ghost","holdSec":9}]}},
         "routines":{"r":{"routineId":"r","title":"R","minutes":1,"steps":[
            {"section":"Warm","flowId":"f","rounds":2},{"section":"End","poseId":"b","holdSec":7,"side":"left","cue":"Rest"},
            {"section":"Bad","poseId":"missing"},{"section":"Bad","flowId":"missing"}]}}}
        """
        let lib = try YogaLibrary(data: Data(json.utf8))
        let steps = lib.steps(forRoutine: "r")
        #expect(steps.map(\.pose.id) == ["a", "b", "a", "b", "b"])          // ghost and missing rows skipped
        #expect(steps.map(\.holdSeconds) == [5, 20, 5, 20, 7])
        #expect(steps.map(\.startSecond) == [0, 5, 25, 30, 50])
        #expect(steps.last?.side == "left" && steps.last?.cue == "Rest")
        #expect(YogaLibrary.totalSeconds(steps) == 57)
        #expect(lib.routines.first?.minutes == 1)
    }

    @Test func creditNamesTheSourceAndLicence() {
        #expect(YogaLibrary.credit.contains("CC BY-SA 4.0"))
        #expect(YogaLibrary.credit.contains("Open Yoga Poses"))
    }
}
