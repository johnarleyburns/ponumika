import Foundation

/// The mood of music for an activity (the prototype's Audio row: "Meditation · Gentle").
public enum MusicStyle: String, Sendable, CaseIterable, Equatable {
    case gentle, upbeat, focus

    public var title: String {
        switch self {
        case .gentle: "Gentle"
        case .upbeat: "Upbeat"
        case .focus: "Focus"
        }
    }

    /// Words searched for on archive.org.
    var keywords: String {
        switch self {
        case .gentle: "ambient OR meditation OR relaxing"
        case .upbeat: "electronic OR dance OR upbeat"
        case .focus: "piano OR classical OR instrumental"
        }
    }

    public static func defaultStyle(for activityID: String) -> MusicStyle {
        switch activityID {
        case "med", "sleep", "yoga": .gentle
        case "run", "cyc", "row", "swim", "ell", "stairs", "box", "dance", "hiit", "walk", "str": .upbeat
        default: .focus
        }
    }
}

/// One playable item from archive.org that passed the rights check.
public struct IATrack: Sendable, Equatable, Identifiable {
    public let id: String
    public let title: String
    public let creator: String
    public let licenseURL: URL?

    public var pageURL: URL { URL(string: "https://archive.org/details/\(id)")! }

    public init(id: String, title: String, creator: String, licenseURL: URL?) {
        self.id = id; self.title = title; self.creator = creator; self.licenseURL = licenseURL
    }

    /// "Title by Creator, CC BY" for the credit line.
    public var credit: String {
        let who = creator.isEmpty ? "" : " by \(creator)"
        return "\(title)\(who), \(ArchiveMusic.licenseName(licenseURL))"
    }
}

/// Music from archive.org, with the same rights rule as Tonearm: public domain, CC0 or plain
/// CC BY only. Non-commercial, no-derivatives and share-alike items are left out. Nothing is
/// fetched until you turn Music on for a run.
public enum ArchiveMusic {
    public static func isPermitted(licenseURL: String?, rights: String?) -> Bool {
        let l = (licenseURL ?? "").lowercased()
        let r = (rights ?? "").lowercased()
        guard !l.isEmpty || !r.isEmpty else { return false }
        for bad in ["-nc", "-nd", "-sa", "noncommercial", "no derivative", "non-commercial"] {
            if l.contains(bad) || r.contains(bad) { return false }
        }
        return l.contains("publicdomain") || l.contains("/zero/") || l.contains("cc0")
            || r.contains("public domain") || r.contains("cc0")
            || l.contains("creativecommons.org/licenses/by/")
    }

    public static func licenseName(_ url: URL?) -> String {
        let l = url?.absoluteString.lowercased() ?? ""
        if l.contains("/zero/") || l.contains("cc0") { return "CC0" }
        if l.contains("publicdomain") { return "Public domain" }
        if l.contains("/licenses/by/") { return "CC BY" }
        return "Public domain"
    }

    public static func searchURL(style: MusicStyle, rows: Int = 40) -> URL {
        let q = "mediatype:audio AND (\(style.keywords)) AND (licenseurl:*publicdomain* OR licenseurl:*creativecommons.org/licenses/by/* OR licenseurl:*creativecommons.org/publicdomain/zero*)"
        var c = URLComponents(string: "https://archive.org/advancedsearch.php")!
        c.queryItems = [URLQueryItem(name: "q", value: q)]
            + ["identifier", "title", "creator", "licenseurl", "rights"].map { URLQueryItem(name: "fl[]", value: $0) }
            + [URLQueryItem(name: "rows", value: String(rows)), URLQueryItem(name: "sort[]", value: "downloads desc"),
               URLQueryItem(name: "output", value: "json")]
        return c.url!
    }

    public static func metadataURL(id: String) -> URL { URL(string: "https://archive.org/metadata/\(id)")! }

    /// A field archive.org returns as either one string or a list of strings.
    private struct OneOrMany: Decodable {
        let first: String
        init(from decoder: Decoder) throws {
            let c = try decoder.singleValueContainer()
            if let s = try? c.decode(String.self) { first = s }
            else if let a = try? c.decode([String].self) { first = a.first ?? "" }
            else { first = "" }
        }
    }

    private struct Search: Decodable {
        struct Response: Decodable {
            struct Doc: Decodable {
                let identifier: String
                let title: OneOrMany?
                let creator: OneOrMany?
                let licenseurl: OneOrMany?
                let rights: OneOrMany?
            }
            let docs: [Doc]
        }
        let response: Response
    }

    /// Search results that pass the rights check, in the order returned.
    public static func tracks(fromSearch data: Data) throws -> [IATrack] {
        try JSONDecoder().decode(Search.self, from: data).response.docs.compactMap { d in
            let license = d.licenseurl?.first
            guard isPermitted(licenseURL: license, rights: d.rights?.first) else { return nil }
            return IATrack(id: d.identifier, title: d.title?.first ?? d.identifier, creator: d.creator?.first ?? "",
                           licenseURL: license.flatMap { URL(string: $0) })
        }
    }

    private struct Metadata: Decodable {
        struct File: Decodable { let name: String; let format: String? }
        let files: [File]?
    }

    /// The first MP3 file of an item, as a download URL.
    public static func mp3URL(fromMetadata data: Data, id: String) -> URL? {
        guard let files = (try? JSONDecoder().decode(Metadata.self, from: data))?.files else { return nil }
        guard let f = files.first(where: { $0.name.lowercased().hasSuffix(".mp3") && ($0.format ?? "").localizedCaseInsensitiveContains("mp3") })
        else { return nil }
        var c = URLComponents(string: "https://archive.org/download/\(id)/")!
        c.path += f.name
        return c.url
    }
}
