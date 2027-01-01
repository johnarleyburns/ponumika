import Foundation
import Testing
@testable import PonumikaCore

@Suite struct PodcastTests {
    private let feed = Data("""
    <?xml version="1.0" encoding="UTF-8"?>
    <rss version="2.0" xmlns:itunes="http://www.itunes.com/dtds/podcast-1.0.dtd"><channel>
    <title>Night &amp; Day</title><itunes:author>Ann</itunes:author><itunes:image href="http://x.org/a.jpg"/>
    <image><url>https://x.org/other.jpg</url><title>Logo</title></image>
    <item><title>Old</title><guid>1</guid><pubDate>Fri, 01 Jan 2027 06:00:00 GMT</pubDate>
      <enclosure url="http://x.org/1.mp3?a=1&amp;b=2" type="audio/mpeg" length="5"/><itunes:duration>1:02:03</itunes:duration></item>
    <item><title><![CDATA[New <one>]]></title><guid>2</guid><pubDate>Sat, 02 Jan 2027 06:00:00 +0000</pubDate>
      <link>https://x.org/2</link><enclosure url="https://x.org/2.mp3" type="audio/mpeg"/><itunes:duration>600</itunes:duration></item>
    <item><title>Again</title><guid>2</guid><enclosure url="https://x.org/2b.mp3" type="audio/mpeg"/></item>
    <item><title>Video</title><guid>3</guid><enclosure url="https://x.org/3.mp4" type="video/mp4"/></item>
    <item><title>Words only</title><guid>4</guid></item>
    </channel></rss>
    """.utf8)

    @Test func aFeedIsReadNewestFirst() throws {
        let r = try #require(PodcastFeed.read(feed))
        #expect(r.title == "Night & Day")
        #expect(r.author == "Ann")
        #expect(r.artwork?.absoluteString == "https://x.org/a.jpg")
        #expect(r.episodes.map(\.title) == ["New <one>", "Old"])
        #expect(r.episodes.map(\.seconds) == [600, 3_723])
        #expect(r.episodes[1].audio.absoluteString == "https://x.org/1.mp3?a=1&b=2")
        #expect(r.episodes[0].page?.absoluteString == "https://x.org/2")
    }

    @Test func aBrokenFeedKeepsWhatCameBefore() throws {
        let cut = feed.prefix(feed.count - 260)
        #expect((PodcastFeed.read(Data(cut))?.episodes.count ?? 0) >= 1)
        #expect(PodcastFeed.read(Data("<html><body>No</body></html>".utf8)) == nil)
        #expect(PodcastFeed.read(Data()) == nil)
    }

    @Test func theDirectoryGivesOnlyShowsWithAFeed() throws {
        let json = Data(#"{"results":[{"collectionName":"A","artistName":"B","feedUrl":"http://x.org/rss","artworkUrl600":"https://x.org/a.jpg"},{"collectionName":"No feed"},{"collectionName":"A2","feedUrl":"https://x.org/rss"}]}"#.utf8)
        let shows = try PodcastDirectory.shows(from: json)
        #expect(shows == [PodcastShow(feed: URL(string: "https://x.org/rss")!, title: "A", author: "B", artwork: URL(string: "https://x.org/a.jpg"))])
        let url = PodcastDirectory.searchURL("health & sleep", country: "US").absoluteString
        #expect(url.contains("term=health%20%26%20sleep"))
        #expect(url.contains("country=US"))
    }

    @Test func onlyWebAddressesPass() {
        #expect(PodcastDirectory.secureURL("file:///etc/passwd") == nil)
        #expect(PodcastDirectory.secureURL("javascript:alert(1)") == nil)
        #expect(PodcastDirectory.secureURL("http://x.org:80/a")?.absoluteString == "https://x.org/a")
    }

    @Test func booksAndEpisodesResumeApart() throws {
        let show = PodcastShow(feed: URL(string: "https://x.org/rss")!, title: "S", author: "", artwork: nil)
        let e = try #require(PodcastFeed.read(feed)?.episodes.first)
        var shelf = BookShelf()
        shelf.put(ShelvedBook(book: Audiobook(id: "b", title: "B", author: ""), chapters: [e.chapter], heardAt: Date(timeIntervalSince1970: 1)))
        var heard = ShelvedBook(book: e.audiobook(of: show), chapters: [e.chapter], heardAt: Date(timeIntervalSince1970: 2))
        shelf.put(heard)
        #expect(shelf.latest(.book)?.id == "b")
        #expect(shelf.latest(.podcast)?.book.author == "S")
        // One that was heard to the end is not offered again.
        heard.finish(at: Date(timeIntervalSince1970: 3))
        shelf.put(heard)
        #expect(shelf.latest(.podcast) == nil)
        #expect(shelf.book(id: heard.id)?.place == BookPlace())
        #expect(shelf.book(id: heard.id)?.finishedAt != nil)
    }

    @Test func shelvesFromEarlierBuildsStillLoad() throws {
        let old = Data(#"{"books":[{"book":{"id":"b","title":"B","author":"A"},"chapters":[],"place":{"chapter":0,"seconds":5},"speed":1,"heardAt":0}]}"#.utf8)
        let shelf = try JSONDecoder().decode(BookShelf.self, from: old)
        #expect(shelf.latest(.book)?.place.seconds == 5)
        #expect(shelf.books[0].book.pageURL?.absoluteString == "https://archive.org/details/b")
    }
}
