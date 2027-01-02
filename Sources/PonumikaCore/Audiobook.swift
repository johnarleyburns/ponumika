import Foundation

/// Something spoken with a place in it: a LibriVox audiobook on archive.org (public
/// domain), or a podcast episode.
public struct Audiobook: Codable, Equatable, Hashable, Sendable, Identifiable {
    /// `music` is only used on the Watch, where your songs are one item.
    public enum Kind: String, Codable, Sendable { case book, podcast, music }

    public let id: String
    public let title: String
    public let author: String

    /// Nil in build 76 and earlier, which had books only.
    private let type: Kind?
    private let page: URL?
    private let cover: URL?

    public init(id: String, title: String, author: String, kind: Kind = .book, page: URL? = nil, cover: URL? = nil) {
        self.id = id; self.title = title; self.author = author
        type = kind == .book ? nil : kind
        self.page = page
        self.cover = cover
    }

    public var kind: Kind { type ?? .book }
    /// Made from your own files: no page, no cover, nothing fetched.
    public var isOwn: Bool { id.hasPrefix(Self.ownPrefix) }
    public static let ownPrefix = "own "
    public var pageURL: URL? { isOwn ? nil : kind == .book ? URL(string: "https://archive.org/details/\(id)") : page }
    public var coverURL: URL? { isOwn ? nil : kind == .book ? URL(string: "https://archive.org/services/img/\(id)") : cover }
}

public struct BookChapter: Codable, Equatable, Sendable {
    public let title: String
    public let url: URL
    /// 0 when archive.org does not say.
    public let seconds: Int

    public init(title: String, url: URL, seconds: Int) { self.title = title; self.url = url; self.seconds = seconds }
}

/// Finding books and their chapters. Nothing is fetched until the Audiobooks page is opened.
public enum LibriVox {
    /// Words only: the search language's own signs and words are left out.
    static func words(_ text: String) -> [String] {
        text.lowercased().split { !$0.isLetter && !$0.isNumber }.map(String.init)
            .filter { !["and", "or", "not", "to"].contains($0) }
    }

    public static func searchURL(_ text: String, rows: Int = 40) -> URL {
        let words = words(text)
        var q = "collection:librivoxaudio AND mediatype:audio"
        if !words.isEmpty {
            let w = words.joined(separator: " AND ")
            q += " AND (title:(\(w)) OR creator:(\(w)))"
        }
        var c = URLComponents(string: "https://archive.org/advancedsearch.php")!
        c.queryItems = [URLQueryItem(name: "q", value: q)]
            + ["identifier", "title", "creator"].map { URLQueryItem(name: "fl[]", value: $0) }
            + [URLQueryItem(name: "rows", value: String(rows)), URLQueryItem(name: "sort[]", value: "downloads desc"),
               URLQueryItem(name: "output", value: "json")]
        return c.url!
    }

    /// A field archive.org returns as one string, a list of strings, or a number.
    private struct Text: Decodable {
        let value: String
        init(from decoder: Decoder) throws {
            let c = try decoder.singleValueContainer()
            if let s = try? c.decode(String.self) { value = s }
            else if let a = try? c.decode([String].self) { value = a.joined(separator: ", ") }
            else if let n = try? c.decode(Double.self) { value = String(n) }
            else { value = "" }
        }
    }

    private struct Search: Decodable {
        struct Response: Decodable {
            struct Doc: Decodable { let identifier: String; let title: Text?; let creator: Text? }
            let docs: [Doc]
        }
        let response: Response
    }

    public static func books(fromSearch data: Data) throws -> [Audiobook] {
        try JSONDecoder().decode(Search.self, from: data).response.docs.map {
            Audiobook(id: $0.identifier, title: $0.title?.value ?? $0.identifier, author: $0.creator?.value ?? "")
        }
    }

    private struct Metadata: Decodable {
        struct File: Decodable { let name: String; let format: String?; let title: Text?; let length: Text? }
        let files: [File]?
    }

    /// One sound file of an archive.org item.
    struct SoundFile {
        let name: String
        let title: String?
        let url: URL
        let seconds: Int

        /// The file's name without its ending, for files that have no title.
        var plainName: String {
            let base = name.split(separator: "/").last.map(String.init) ?? name
            return String(base.dropLast(4)).replacingOccurrences(of: "_", with: " ")
        }
    }

    /// The MP3s of an item in order, in the first of `formats` it has: one file a part.
    static func files(fromMetadata data: Data, id: String, formats: [String]) -> [SoundFile] {
        guard let files = (try? JSONDecoder().decode(Metadata.self, from: data))?.files else { return [] }
        let mp3 = files.filter { $0.name.lowercased().hasSuffix(".mp3") }
        let chosen = formats.lazy.map { format in mp3.filter { $0.format == format } }.first { !$0.isEmpty } ?? mp3
        return chosen.sorted { $0.name.compare($1.name, options: [.numeric, .caseInsensitive]) == .orderedAscending }
            .compactMap { f in
                var c = URLComponents(string: "https://archive.org/download/\(id)/")
                c?.path += f.name
                guard let url = c?.url else { return nil }
                let title = f.title?.value.trimmingCharacters(in: .whitespaces) ?? ""
                return SoundFile(name: f.name, title: title.isEmpty ? nil : title, url: url, seconds: seconds(f.length?.value ?? ""))
            }
    }

    /// The chapters in order, one file each: the small MP3s when there are any.
    public static func chapters(fromMetadata data: Data, id: String) -> [BookChapter] {
        files(fromMetadata: data, id: id, formats: ["64Kbps MP3", "128Kbps MP3", "VBR MP3"]).enumerated().map { i, f in
            BookChapter(title: f.title ?? "Part \(i + 1)", url: f.url, seconds: f.seconds)
        }
    }

    /// "754.21", "12:34" or "1:02:03".
    static func seconds(_ text: String) -> Int {
        let parts = text.split(separator: ":").map { Double($0) ?? 0 }
        return Int(parts.reduce(0) { $0 * 60 + $1 })
    }
}

/// Where you are in a book.
public struct BookPlace: Codable, Equatable, Sendable {
    public var chapter: Int
    public var seconds: Double
    public init(chapter: Int = 0, seconds: Double = 0) { self.chapter = chapter; self.seconds = seconds }
}

/// A place you marked, or a chapter named inside one of your own files.
public struct Bookmark: Codable, Equatable, Sendable, Identifiable {
    public enum Kind: String, Codable, Sendable { case mine, chapter }
    public let id: String
    public let place: BookPlace
    public var note: String
    public let kind: Kind

    public init(id: String = UUID().uuidString, place: BookPlace, note: String = "", kind: Kind = .mine) {
        self.id = id; self.place = place; self.note = note; self.kind = kind
    }
}

public struct ShelvedBook: Codable, Equatable, Sendable, Identifiable {
    public var id: String { book.id }
    public let book: Audiobook
    public var chapters: [BookChapter]
    public var place = BookPlace()
    public var speed = 1.0
    public var heardAt: Date
    /// Heard to the end. Playing it again clears this.
    public var finishedAt: Date?
    /// Nil in build 82 and earlier.
    private var marks: [Bookmark]?

    /// In the order of the book.
    public var bookmarks: [Bookmark] {
        (marks ?? []).sorted { ($0.place.chapter, $0.place.seconds) < ($1.place.chapter, $1.place.seconds) }
    }

    public mutating func add(_ mark: Bookmark) {
        guard chapters.indices.contains(mark.place.chapter) else { return }
        marks = (marks ?? []) + [mark]
    }

    public mutating func removeBookmark(id: String) { marks?.removeAll { $0.id == id } }

    public init(book: Audiobook, chapters: [BookChapter], heardAt: Date) {
        self.book = book; self.chapters = chapters; self.heardAt = heardAt
    }

    public mutating func finish(at now: Date) {
        finishedAt = now
        place = BookPlace()
    }

    /// The place after moving by `delta` seconds, across chapters, never before the start.
    public func place(movedBy delta: Double) -> BookPlace {
        var p = BookPlace(chapter: min(max(0, place.chapter), max(0, chapters.count - 1)), seconds: place.seconds + delta)
        while p.seconds < 0 {
            guard p.chapter > 0, chapters[p.chapter - 1].seconds > 0 else { p.seconds = 0; break }
            p.chapter -= 1
            p.seconds += Double(chapters[p.chapter].seconds)
        }
        while p.chapter < chapters.count - 1, chapters[p.chapter].seconds > 0, p.seconds >= Double(chapters[p.chapter].seconds) {
            p.seconds -= Double(chapters[p.chapter].seconds)
            p.chapter += 1
        }
        return p
    }

    /// Seconds left from here to the end; nil when a length is not known.
    public var secondsLeft: Int? {
        guard !chapters.isEmpty, chapters.allSatisfy({ $0.seconds > 0 }), chapters.indices.contains(place.chapter) else { return nil }
        return max(0, chapters[place.chapter...].reduce(0) { $0 + $1.seconds } - Int(place.seconds))
    }
}

/// The books you started, newest first. Kept on this device only.
public struct BookShelf: Codable, Equatable, Sendable {
    public private(set) var books: [ShelvedBook]
    public init(books: [ShelvedBook] = []) { self.books = books }

    public var latest: ShelvedBook? { books.max { $0.heardAt < $1.heardAt } }

    /// The one to go on with: the last of its kind that was not heard to the end.
    public func latest(_ kind: Audiobook.Kind) -> ShelvedBook? {
        books.filter { $0.book.kind == kind && $0.finishedAt == nil }.max { $0.heardAt < $1.heardAt }
    }
    public var newestFirst: [ShelvedBook] { books.sorted { $0.heardAt > $1.heardAt } }
    public func book(id: String) -> ShelvedBook? { books.first { $0.id == id } }

    /// Adds or renews a book. Its place is part of what you pass: nothing else changes.
    public mutating func put(_ b: ShelvedBook) {
        if let i = books.firstIndex(where: { $0.id == b.id }) { books[i] = b } else { books.append(b) }
    }

    public mutating func remove(id: String) { books.removeAll { $0.id == id } }
}
