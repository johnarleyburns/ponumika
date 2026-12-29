import Foundation
import FreeYogaDBPlusPlusMedia

/// The bundled photograph for a yoga pose, with the credit its licence needs.
/// Phone only: the Watch shows no pictures.
public struct YogaPhoto: Sendable, Equatable {
    public let url: URL
    /// Ready-to-display credit (author, licence, source link, changes made).
    public let attribution: String
    public let altText: String
    /// True when the photo shows the closest base pose, not this exact pose.
    public let isRepresentative: Bool

    public static func photo(forPoseId poseId: String) -> YogaPhoto? {
        guard let record = FreeYogaDBPlusPlusMedia.YogaMedia.record(forPoseId: poseId),
              let url = FreeYogaDBPlusPlusMedia.YogaMedia.url(forMediaFile: record.file) else { return nil }
        return YogaPhoto(url: url, attribution: record.attributionText, altText: record.altText,
                         isRepresentative: record.representative)
    }

    /// Every credit, for a credits screen.
    public static func allAttributions() -> [String] {
        FreeYogaDBPlusPlusMedia.YogaMedia.records().map(\.attributionText)
    }
}
