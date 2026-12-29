import Foundation
import Testing
import PonumikaYoga
@testable import PonumikaYogaPhotos

@Suite struct YogaPhotoTests {
    @Test func everyPoseHasAPhotoAndACredit() throws {
        let lib = try YogaLibrary.bundled()
        var checked = 0
        for routine in lib.routines {
            for step in lib.steps(forRoutine: routine.id) {
                let photo = try #require(YogaPhoto.photo(forPoseId: step.pose.id), "\(step.pose.id)")
                #expect(FileManager.default.fileExists(atPath: photo.url.path), "\(step.pose.id)")
                #expect(!photo.attribution.isEmpty, "\(step.pose.id)")
                checked += 1
            }
        }
        #expect(checked > 50)
    }

    @Test func unknownPoseHasNoPhoto() {
        #expect(YogaPhoto.photo(forPoseId: "no-such-pose") == nil)
    }

    @Test func allAttributionsCoverEveryPhoto() {
        #expect(YogaPhoto.allAttributions().count == 340)
    }
}
