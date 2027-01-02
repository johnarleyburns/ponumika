import Foundation
#if canImport(FoundationXML)
import FoundationXML // tests on Linux
#endif

/// A podcast, by its own feed. Any feed works, so nothing ties you to one directory.
public struct PodcastShow: Codable, Equatable, Hashable, Sendable, Identifiable {
    public let feed: URL
    public let title: String
    public let author: String
    public let artwork: URL?

    public var id: String { feed.absoluteString }

    public init(feed: URL, title: String, author: String, artwork: URL?) {
        self.feed = feed; self.title = title; self.author = author; self.artwork = artwork
    }
}

public struct PodcastEpisode: Equatable, Hashable, Sendable, Identifiable {
    public let id: String
    public let title: String
    public let audio: URL
    public let published: Date?
    /// 0 when the feed does not say.
    public let seconds: Int
    public let page: URL?

    /// The episode as the player keeps it: one part, with its own place and speed.
    public func audiobook(of show: PodcastShow) -> Audiobook {
        Audiobook(id: "podcast " + show.id + " " + id, title: title, author: show.title, kind: .podcast, page: page, cover: show.artwork)
    }

    public var chapter: BookChapter { BookChapter(title: title, url: audio, seconds: seconds) }
}

/// Finds shows in Apple's public podcast directory. No account and no key.
public enum PodcastDirectory {
    public static func searchURL(_ text: String, country: String?) -> URL {
        var c = URLComponents(string: "https://itunes.apple.com/search")!
        c.queryItems = [URLQueryItem(name: "media", value: "podcast"), URLQueryItem(name: "limit", value: "40"),
                        URLQueryItem(name: "term", value: text)]
        if let country, country.count == 2 { c.queryItems?.append(URLQueryItem(name: "country", value: country)) }
        return c.url!
    }

    private struct Answer: Decodable {
        struct Show: Decodable {
            let collectionName: String?
            let artistName: String?
            let feedUrl: String?
            let artworkUrl600: String?
            let artworkUrl100: String?
        }
        let results: [Show]
    }

    public static func shows(from data: Data) throws -> [PodcastShow] {
        var seen: Set<String> = []
        return try JSONDecoder().decode(Answer.self, from: data).results.compactMap { r in
            // Some shows have no public feed; those cannot be played here.
            guard let feed = r.feedUrl.flatMap(secureURL), seen.insert(feed.absoluteString).inserted else { return nil }
            return PodcastShow(feed: feed, title: r.collectionName ?? "Podcast", author: r.artistName ?? "",
                               artwork: (r.artworkUrl600 ?? r.artworkUrl100).flatMap(secureURL))
        }
    }

    /// The same address over https: iPhone blocks plain http, and hosts answer on both.
    public static func secureURL(_ text: String) -> URL? {
        let t = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard var c = URLComponents(string: t), let scheme = c.scheme?.lowercased(), ["http", "https"].contains(scheme),
              c.host?.isEmpty == false else { return nil }
        c.scheme = "https"
        if c.port == 80 { c.port = nil }
        return c.url
    }
}

/// Reads a podcast feed (RSS 2.0 with the iTunes tags).
public enum PodcastFeed {
    public struct Result: Equatable, Sendable {
        public let title: String
        public let author: String
        public let artwork: URL?
        public let episodes: [PodcastEpisode]
    }

    public static let maxEpisodes = 300

    /// Nil when the data is not a feed. Newest episodes first. A feed that breaks off
    /// half-way still gives the episodes before the break.
    public static func read(_ data: Data) -> Result? {
        let reader = Reader()
        let parser = XMLParser(data: data)
        parser.delegate = reader
        parser.parse()
        guard reader.isFeed else { return nil }
        let newestFirst = reader.episodes.enumerated().sorted { a, b in
            switch (a.element.published, b.element.published) {
            case let (x?, y?) where x != y: x > y
            default: a.offset < b.offset
            }
        }.map(\.element)
        return Result(title: reader.title, author: reader.author, artwork: reader.artwork,
                      episodes: Array(newestFirst.prefix(maxEpisodes)))
    }

    private final class Reader: NSObject, XMLParserDelegate {
        var isFeed = false
        var title = ""
        var author = ""
        var artwork: URL?
        var episodes: [PodcastEpisode] = []
        private var path: [String] = []
        private var text = ""
        private var item: [String: String]?
        private var ids: Set<String> = []

        func parser(_ parser: XMLParser, didStartElement name: String, namespaceURI: String?, qualifiedName: String?,
                    attributes: [String: String] = [:]) {
            path.append(name)
            text = ""
            switch name {
            case "channel": isFeed = true
            case "item": item = [:]
            case "enclosure":
                // The first sound file counts; video and documents do not.
                let type = attributes["type"] ?? ""
                if item != nil, item?["audio"] == nil, type.isEmpty || type.hasPrefix("audio") { item?["audio"] = attributes["url"] }
            case "itunes:image":
                if item == nil, artwork == nil { artwork = attributes["href"].flatMap(PodcastDirectory.secureURL) }
            default: break
            }
        }

        func parser(_ parser: XMLParser, foundCharacters string: String) { text += string }
        func parser(_ parser: XMLParser, foundCDATA block: Data) { text += String(decoding: block, as: UTF8.self) }

        func parser(_ parser: XMLParser, didEndElement name: String, namespaceURI: String?, qualifiedName: String?) {
            let value = text.trimmingCharacters(in: .whitespacesAndNewlines)
            text = ""
            path.removeLast()
            if name == "item" {
                finishItem()
            } else if item != nil, path.last == "item" {
                if ["title", "guid", "pubDate", "itunes:duration", "link"].contains(name), item?[name] == nil { item?[name] = value }
            } else if path.last == "channel" {
                if name == "title", title.isEmpty { title = value }
                if name == "itunes:author", author.isEmpty { author = value }
            } else if name == "url", path.last == "image", item == nil, artwork == nil {
                artwork = PodcastDirectory.secureURL(value)
            }
        }

        private func finishItem() {
            defer { item = nil }
            guard let item, let audio = item["audio"].flatMap(PodcastDirectory.secureURL) else { return }
            let id = item["guid"].flatMap { $0.isEmpty ? nil : $0 } ?? audio.absoluteString
            guard ids.insert(id).inserted else { return }
            episodes.append(PodcastEpisode(id: id, title: item["title"].flatMap { $0.isEmpty ? nil : $0 } ?? "Episode", audio: audio,
                                           published: item["pubDate"].flatMap(PodcastFeed.date),
                                           seconds: LibriVox.seconds(item["itunes:duration"] ?? ""),
                                           page: item["link"].flatMap(PodcastDirectory.secureURL)))
        }
    }

    /// "Fri, 01 Jan 2027 06:00:00 GMT", with or without the weekday and the seconds.
    static func date(_ text: String) -> Date? {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        for format in ["EEE, d MMM yyyy HH:mm:ss Z", "EEE, d MMM yyyy HH:mm:ss zzz", "d MMM yyyy HH:mm:ss Z",
                       "EEE, d MMM yyyy HH:mm Z", "EEE, d MMM yyyy HH:mm zzz"] {
            f.dateFormat = format
            if let d = f.date(from: text) { return d }
        }
        return nil
    }
}
