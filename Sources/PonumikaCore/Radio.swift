import Foundation

/// A live station, played straight from its own address.
public struct RadioStation: Codable, Equatable, Sendable, Identifiable {
    public var id: String { url.absoluteString }
    public let title: String
    public let detail: String
    public let url: URL
    public let page: URL?

    public init(title: String, detail: String = "", url: URL, page: URL? = nil) {
        self.title = title; self.detail = detail; self.url = url; self.page = page
    }

    /// Only stations that publish their address for other players. KEXP does, on the page
    /// named here (read 2 January 2027). The prototype also had SomaFM, BBC World Service
    /// and Radio Swiss Classic; ask them before adding them.
    public static let builtIn = [
        RadioStation(title: "KEXP 90.3 Seattle", detail: "Music and talk", url: URL(string: "https://kexp.streamguys1.com/kexp160.aac")!,
                     page: URL(string: "https://kexp.org/streaming-urls"))
    ]

    /// True for an address that holds a list of streams instead of sound. An .m3u8 plays as it is.
    public static func isList(_ url: URL) -> Bool { ["pls", "m3u"].contains(url.pathExtension.lowercased()) }

    /// The first stream named in a .pls or .m3u list.
    public static func firstStream(inList text: String) -> URL? {
        for line in text.split(whereSeparator: \.isNewline) {
            var s = line.trimmingCharacters(in: .whitespaces)
            if s.lowercased().hasPrefix("file"), let eq = s.firstIndex(of: "=") { s = String(s[s.index(after: eq)...]) }
            if let url = PodcastDirectory.secureURL(s), url.host() != nil { return url }
        }
        return nil
    }
}
