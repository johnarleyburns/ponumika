import Foundation

/// An activity you add yourself (Judo, Tai chi, a painting class). It borrows one of
/// the prototype's scenes ("Looks like") and has no tips: tips are never invented
/// for something Ponumika has no source for.
public struct CustomActivity: Sendable, Equatable, Codable, Identifiable {
    public let id: String
    public var name: String
    public var category: ActivityGroup
    public var minutes: Int
    public var openEnded: Bool
    public var figureID: String

    public static let maxNameLength = 40

    /// Validates the form: a non-empty name, a length from 1 to 600 minutes, and a scene that exists.
    public static func make(id: String, name: String, category: ActivityGroup, minutes: Int,
                            openEnded: Bool, figureID: String) -> CustomActivity? {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, trimmed.count <= maxNameLength,
              ActivityCatalog.entry(id: figureID) != nil else { return nil }
        return CustomActivity(id: id, name: trimmed, category: category, minutes: min(600, max(1, minutes)),
                              openEnded: openEnded, figureID: figureID)
    }

    /// The catalog entry the rest of the app runs: the chosen scene's colours and figure,
    /// this activity's own id and name.
    public var entry: CatalogEntry {
        let base = ActivityCatalog.entry(id: figureID) ?? ActivityCatalog.all[0]
        return CatalogEntry(id: id, name: name, summary: "Yours", bpm: base.bpm, group: category,
                            mode: .glance, gradient: base.gradient, figure: base.figure, figureID: base.id)
    }
}
