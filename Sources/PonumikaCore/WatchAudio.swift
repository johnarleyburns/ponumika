import Foundation

/// Sound kept on the Watch, so it plays without the iPhone. The iPhone sends what a book,
/// an episode or your music is made of; the Watch downloads the files itself. Your own
/// files have no web address, so the iPhone sends those.
public enum WatchAudio {
    /// Your music goes as one item under this id; sending again replaces it.
    public static let musicID = "my music"
    /// How much is kept ready: from your place on, about this long.
    public static let secondsAhead = 5 * 3600

    private static let ownScheme = "ponumika-file"

    /// The address that stands for one of your own files.
    public static func ownFileURL(_ name: String) -> URL? { URL(string: "\(ownScheme)://file/\(name)") }
    public static func isOwnFile(_ url: URL) -> Bool { url.scheme == ownScheme }

    /// The name a file has on the Watch: the same for the same address, every time.
    public static func fileName(_ url: URL) -> String {
        if isOwnFile(url) { return url.lastPathComponent }
        var hash: UInt64 = 0xcbf2_9ce4_8422_2325
        for byte in url.absoluteString.utf8 { hash = (hash ^ UInt64(byte)) &* 0x100_0000_01b3 }
        let type = url.pathExtension.lowercased()
        return String(hash, radix: 16) + "." + (["mp3", "m4a", "m4b", "aac", "wav", "flac"].contains(type) ? type : "mp3")
    }

    /// Your songs as one item. Songs without an address yet are left out.
    public static func item(of songs: [Song], title: String, at now: Date) -> ShelvedBook {
        let chapters = songs.compactMap { s -> BookChapter? in
            switch s.source {
            case .file(let name): return ownFileURL(name).map { BookChapter(title: s.title, url: $0, seconds: s.seconds) }
            case .archive(_, let url, _): return url.map { BookChapter(title: s.title + " · " + s.credit, url: $0, seconds: s.seconds) }
            }
        }
        return ShelvedBook(book: Audiobook(id: musicID, title: title, author: "", kind: .music), chapters: chapters, heardAt: now)
    }

    /// Smaller for the trip to the Watch: a long book has hundreds of addresses.
    public static func pack(_ item: ShelvedBook) -> Data? {
        guard let json = try? JSONEncoder().encode(item) else { return nil }
        #if canImport(Darwin)
        return try? (json as NSData).compressed(using: .lzfse) as Data
        #else
        return json // tests on Linux, which has no LZFSE
        #endif
    }

    public static func unpack(_ data: Data) -> ShelvedBook? {
        #if canImport(Darwin)
        guard let json = try? (data as NSData).decompressed(using: .lzfse) as Data else { return nil }
        #else
        let json = data
        #endif
        return try? JSONDecoder().decode(ShelvedBook.self, from: json)
    }
}

public extension ShelvedBook {
    /// The parts to have on the Watch: from your place on, until `seconds` are covered.
    /// Music has no place, so it starts at the top. A part of unknown length counts as half an hour.
    func partsAhead(seconds limit: Int = WatchAudio.secondsAhead) -> [BookChapter] {
        guard !chapters.isEmpty, finishedAt == nil else { return [] }
        let start = book.kind == .music ? 0 : min(max(0, place.chapter), chapters.count - 1)
        var total = 0
        var out: [BookChapter] = []
        for c in chapters[start...] {
            if total >= limit { break }
            out.append(c)
            total += c.seconds > 0 ? c.seconds : 1800
        }
        return out
    }
}

public extension BookShelf {
    /// The files still wanted: one part back from your place and everything after it, and
    /// all of your music.
    var filesInUse: Set<String> {
        Set(books.flatMap { b in
            b.chapters.dropFirst(b.book.kind == .music ? 0 : max(0, b.place.chapter - 1)).map { WatchAudio.fileName($0.url) }
        })
    }
}

/// Where you are, sent between iPhone and Watch after listening.
public struct HeardUpdate: Codable, Equatable, Sendable {
    public let id: String
    public let place: BookPlace
    public let heardAt: Date
    public let finishedAt: Date?

    public init(_ b: ShelvedBook) { id = b.id; place = b.place; heardAt = b.heardAt; finishedAt = b.finishedAt }
}

public extension BookShelf {
    /// Takes the place from the other device when you listened there later. Returns
    /// whether anything changed.
    mutating func adopt(_ update: HeardUpdate) -> Bool {
        guard var b = book(id: update.id), b.book.kind != .music, update.heardAt > b.heardAt,
              b.chapters.indices.contains(update.place.chapter) else { return false }
        b.place = update.place
        b.heardAt = update.heardAt
        b.finishedAt = update.finishedAt
        put(b)
        return true
    }

    /// Takes an item sent by the iPhone. Parts come from there; the later place wins.
    mutating func receive(_ sent: ShelvedBook) {
        var new = sent
        if let old = book(id: sent.id), old.book.kind != .music, old.heardAt > sent.heardAt,
           sent.chapters.indices.contains(old.place.chapter) {
            new.place = old.place
            new.heardAt = old.heardAt
            new.finishedAt = old.finishedAt
            new.speed = old.speed
        }
        put(new)
    }
}

/// What to play from Apple Music during activities. Only what finds it again is kept.
public struct AppleMusicPick: Codable, Equatable, Sendable {
    public enum Kind: String, Codable, Sendable { case playlist, album, song }
    public let kind: Kind
    public let id: String
    public let title: String
    /// From your own library, not the catalogue.
    public let isLibrary: Bool

    public init(kind: Kind, id: String, title: String, isLibrary: Bool) {
        self.kind = kind; self.id = id; self.title = title; self.isLibrary = isLibrary
    }
}
