import Foundation

/// A song in your library or in the queue: a file you added, or one from archive.org
/// with its licence.
public struct Song: Codable, Equatable, Hashable, Sendable, Identifiable {
    public enum Source: Codable, Equatable, Hashable, Sendable {
        /// A copy in the app's own folder; only the name is kept, since the folder can move.
        case file(name: String)
        /// `url` is nil until the item's files have been looked up.
        case archive(item: String, url: URL?, license: URL?)
    }

    public let id: String
    public var title: String
    public var artist: String
    public let source: Source
    /// 0 when not known.
    public let seconds: Int
    public var isFavorite: Bool

    public init(id: String, title: String, artist: String, source: Source, seconds: Int = 0, isFavorite: Bool = false) {
        self.id = id; self.title = title; self.artist = artist; self.source = source
        self.seconds = seconds; self.isFavorite = isFavorite
    }

    /// A search result before its files are known.
    public init(_ track: IATrack) {
        self.init(id: "ia " + track.id, title: track.title, artist: track.creator,
                  source: .archive(item: track.id, url: nil, license: track.licenseURL))
    }

    public var pageURL: URL? {
        if case .archive(let item, _, _) = source { return URL(string: "https://archive.org/details/\(item)") }
        return nil
    }

    /// "Ann, CC BY, archive.org", or just the artist for your own file.
    public var credit: String {
        switch source {
        case .file: return artist.isEmpty ? "Your file" : artist
        case .archive(_, _, let license):
            return (artist.isEmpty ? [] : [artist]).joined() + (artist.isEmpty ? "" : ", ")
                + ArchiveMusic.licenseName(license) + ", archive.org"
        }
    }
}

public struct MusicLibrary: Codable, Equatable, Sendable {
    public private(set) var songs: [Song]
    public init(songs: [Song] = []) { self.songs = songs }

    public func contains(_ id: String) -> Bool { songs.contains { $0.id == id } }

    /// Adds what is not there yet; what is there keeps its star.
    public mutating func add(_ new: [Song]) {
        for s in new where !contains(s.id) { songs.append(s) }
    }

    public mutating func remove(id: String) { songs.removeAll { $0.id == id } }

    public mutating func toggleFavorite(id: String) {
        guard let i = songs.firstIndex(where: { $0.id == id }) else { return }
        songs[i].isFavorite.toggle()
    }

    /// By title, and only those whose title or artist holds every word typed.
    public func list(favoritesOnly: Bool = false, matching text: String = "") -> [Song] {
        let words = text.split(separator: " ")
        return songs.filter { s in
            (!favoritesOnly || s.isFavorite) && words.allSatisfy { "\(s.title) \(s.artist)".localizedStandardContains($0) }
        }
        .sorted { $0.title.localizedStandardCompare($1.title) == .orderedAscending }
    }
}

public extension ArchiveMusic {
    /// Free music by title, artist or kind, from the collections that labels and curators
    /// fill. Open community uploads are left out: many carry a licence their uploader could
    /// not give. The slashes are escaped because archive.org reads a bare one as a pattern
    /// and then answers with an error.
    static func searchURL(text: String, rows: Int = 40) -> URL {
        let words = LibriVox.words(text)
        var q = "mediatype:audio AND collection:(netlabels OR freemusicarchive)"
            + #" AND (licenseurl:*publicdomain* OR licenseurl:*creativecommons.org\/licenses\/by\/*)"#
        if !words.isEmpty {
            let w = words.joined(separator: " AND ")
            q += " AND (title:(\(w)) OR creator:(\(w)) OR subject:(\(w)))"
        }
        var c = URLComponents(string: "https://archive.org/advancedsearch.php")!
        c.queryItems = [URLQueryItem(name: "q", value: q)]
            + ["identifier", "title", "creator", "licenseurl", "rights"].map { URLQueryItem(name: "fl[]", value: $0) }
            + [URLQueryItem(name: "rows", value: String(rows)), URLQueryItem(name: "sort[]", value: "downloads desc"),
               URLQueryItem(name: "output", value: "json")]
        return c.url!
    }

    /// Every song of an item, in order.
    static func songs(fromMetadata data: Data, of item: IATrack) -> [Song] {
        let files = LibriVox.files(fromMetadata: data, id: item.id, formats: ["VBR MP3", "128Kbps MP3", "64Kbps MP3"])
        return files.map { f in
            Song(id: "ia \(item.id)/\(f.name)", title: f.title ?? (files.count == 1 ? item.title : f.plainName), artist: item.creator,
                 source: .archive(item: item.id, url: f.url, license: item.licenseURL), seconds: f.seconds)
        }
    }
}
