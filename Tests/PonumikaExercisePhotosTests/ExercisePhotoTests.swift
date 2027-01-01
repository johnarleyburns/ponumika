import Foundation
import Testing
import PonumikaExercises
@testable import PonumikaExercisePhotos

@Suite struct ExercisePhotoTests {
    @Test func everyExerciseHasTwoPhotosAndACredit() throws {
        let all = try ExerciseLibrary.bundled().search("", limit: .max)
        #expect(all.count > 900)
        let missing = all.filter { e in
            guard let p = ExercisePhoto.photo(forExerciseID: e.id) else { return true }
            return p.credit.isEmpty || !FileManager.default.fileExists(atPath: p.start.path)
                || !FileManager.default.fileExists(atPath: p.end.path)
        }
        #expect(missing.map(\.id) == [])
    }

    @Test func unknownExerciseHasNoPhoto() {
        #expect(ExercisePhoto.photo(forExerciseID: "no-such-exercise") == nil)
        #expect(ExercisePhoto.photo(forExerciseID: "") == nil)
    }

    @Test func shareAlikeCreditsNameTheLicence() {
        let credits = ExercisePhoto.otherCredits()
        #expect(!credits.isEmpty)
        #expect(credits.contains { $0.contains("creativecommons.org/licenses/by-sa") })
    }
}
