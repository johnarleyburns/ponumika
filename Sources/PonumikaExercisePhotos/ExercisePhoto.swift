import Foundation
import FreeExerciseDBPlusPlusImages

/// The two bundled pictures of an exercise, start and end, with their credit.
/// Phone only: the Watch shows no photos.
public struct ExercisePhoto: Sendable, Equatable {
    public let start: URL
    public let end: URL
    /// Who made the pictures and under which licence, ready to show.
    public let credit: String
    /// Drawn by AI and not checked by a coach.
    public let isIllustration: Bool

    public static func photo(forExerciseID id: String) -> ExercisePhoto? {
        let urls = ExerciseImages.imageURLs(forExerciseId: id)
        guard urls.count == 2, let c = ExerciseImages.credit(forExerciseId: id) else { return nil }
        return ExercisePhoto(start: urls[0], end: urls[1], credit: line(c), isIllustration: c.aiGenerated)
    }

    /// Every credit that differs from the main collection's, each with its exercises' ids.
    public static func otherCredits() -> [String] {
        Set(ExerciseImages.additionCredits.values.map(line)).sorted()
    }

    private static func line(_ c: ExerciseImageCredit) -> String {
        var parts = [c.credit]
        if !c.credit.contains(c.license) { parts.append(c.license) }
        if !c.licenseUrl.isEmpty { parts.append(c.licenseUrl) }
        if !c.modifications.isEmpty { parts.append(c.modifications) }
        return parts.joined(separator: " ")
    }
}
