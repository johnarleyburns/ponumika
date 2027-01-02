import Foundation
import Testing
@testable import PonumikaCore

@Suite struct ListeningTests {
    private func book(_ id: String = "b") -> ShelvedBook {
        ShelvedBook(book: Audiobook(id: id, title: "T", author: "A"),
                    chapters: [BookChapter(title: "1", url: URL(string: "https://x.org/1.mp3")!, seconds: 100),
                               BookChapter(title: "2", url: URL(string: "https://x.org/2.mp3")!, seconds: 100)], heardAt: Date(timeIntervalSince1970: 0))
    }

    @Test func bookmarksKeepTheOrderOfTheBook() {
        var b = book()
        b.add(Bookmark(id: "late", place: BookPlace(chapter: 1, seconds: 5)))
        b.add(Bookmark(id: "early", place: BookPlace(chapter: 0, seconds: 50), note: "Here"))
        b.add(Bookmark(id: "nowhere", place: BookPlace(chapter: 9)))
        #expect(b.bookmarks.map(\.id) == ["early", "late"])
        b.removeBookmark(id: "early")
        #expect(b.bookmarks.map(\.id) == ["late"])
    }

    @Test func aShelfFromAnOlderBuildStillReads() throws {
        let old = #"{"books":[{"book":{"id":"b","title":"T","author":"A"},"chapters":[{"title":"1","url":"https://x.org/1.mp3","seconds":9}],"place":{"chapter":0,"seconds":4},"speed":1.5,"heardAt":0}]}"#
        var b = try #require(try JSONDecoder().decode(BookShelf.self, from: Data(old.utf8)).books.first)
        #expect(b.place.seconds == 4)
        #expect(b.bookmarks.isEmpty)
        b.add(Bookmark(place: BookPlace()))
        #expect(try JSONDecoder().decode(ShelvedBook.self, from: JSONEncoder().encode(b)) == b)
    }

    @Test func ownBooksPointNowhere() {
        let own = Audiobook(id: Audiobook.ownPrefix + "1", title: "Mine", author: "")
        #expect(own.isOwn && own.kind == .book && own.pageURL == nil && own.coverURL == nil)
        #expect(!book().book.isOwn && book().book.coverURL != nil)
    }

    @Test func stationLists() {
        #expect(RadioStation.isList(URL(string: "https://a.org/x.PLS")!))
        #expect(!RadioStation.isList(URL(string: "https://a.org/x.m3u8")!))
        #expect(RadioStation.firstStream(inList: "[playlist]\nNumberOfEntries=1\nFile1=https://a.org/live\nTitle1=A")?.absoluteString == "https://a.org/live")
        #expect(RadioStation.firstStream(inList: "#EXTM3U\n#EXTINF:-1,A\nhttps://a.org/b\n")?.absoluteString == "https://a.org/b")
        #expect(RadioStation.firstStream(inList: "nothing") == nil)
        #expect(RadioStation.builtIn.allSatisfy { $0.url.scheme == "https" && $0.page != nil })
    }
}
