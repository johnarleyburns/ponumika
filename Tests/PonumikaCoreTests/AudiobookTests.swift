import Foundation
import Testing
@testable import PonumikaCore

@Suite struct AudiobookTests {
    private func shelved(_ lengths: [Int], chapter: Int = 0, at seconds: Double = 0) -> ShelvedBook {
        var b = ShelvedBook(book: Audiobook(id: "b", title: "B", author: "A"),
                            chapters: lengths.enumerated().map { BookChapter(title: "\($0.offset)", url: URL(string: "https://archive.org/\($0.offset)")!, seconds: $0.element) },
                            heardAt: Date(timeIntervalSince1970: 0))
        b.place = BookPlace(chapter: chapter, seconds: seconds)
        return b
    }

    @Test func searchKeepsOnlyWords() {
        let q = URLComponents(url: LibriVox.searchURL("War and \"Peace\": (Tolstoy)"), resolvingAgainstBaseURL: false)?
            .queryItems?.first { $0.name == "q" }?.value
        #expect(q == "collection:librivoxaudio AND mediatype:audio AND (title:(war AND peace AND tolstoy) OR creator:(war AND peace AND tolstoy))")
        #expect(!LibriVox.searchURL("  ").absoluteString.contains("title:"))
    }

    @Test func booksAndChaptersAreRead() throws {
        let found = try LibriVox.books(fromSearch: Data(#"{"response":{"docs":[{"identifier":"art_of_war","title":"The Art of War","creator":["Sun Tzu","Giles"]},{"identifier":"x"}]}}"#.utf8))
        #expect(found[0] == Audiobook(id: "art_of_war", title: "The Art of War", author: "Sun Tzu, Giles"))
        #expect(found[1].title == "x")
        let chapters = LibriVox.chapters(fromMetadata: Data("""
        {"files":[{"name":"w_10.mp3","format":"64Kbps MP3","title":"Ten","length":"12:34"},
        {"name":"w_2.mp3","format":"64Kbps MP3","length":"754.21"},
        {"name":"w_2_big.mp3","format":"128Kbps MP3","title":"Two"},{"name":"cover.jpg","format":"JPEG"}]}
        """.utf8), id: "w")
        #expect(chapters.map(\.title) == ["Part 1", "Ten"])
        #expect(chapters.map(\.seconds) == [754, 754])
        #expect(chapters[0].url.absoluteString == "https://archive.org/download/w/w_2.mp3")
        #expect(LibriVox.chapters(fromMetadata: Data("{}".utf8), id: "w").isEmpty)
        #expect(LibriVox.seconds("1:02:03") == 3_723)
    }

    @Test func skippingCrossesChapters() {
        #expect(shelved([100, 200], at: 95).place(movedBy: 15) == BookPlace(chapter: 1, seconds: 10))
        #expect(shelved([100, 200], chapter: 1, at: 5).place(movedBy: -15) == BookPlace(chapter: 0, seconds: 90))
        #expect(shelved([100, 200], at: 5).place(movedBy: -15) == BookPlace(chapter: 0, seconds: 0))
        #expect(shelved([100, 200], chapter: 1, at: 195).place(movedBy: 15) == BookPlace(chapter: 1, seconds: 210))
        #expect(shelved([0, 0], at: 50).place(movedBy: 15) == BookPlace(chapter: 0, seconds: 65))
        #expect(shelved([]).place(movedBy: -5) == BookPlace())
    }

    @Test func timeLeft() {
        #expect(shelved([100, 200], chapter: 1, at: 50).secondsLeft == 150)
        #expect(shelved([100, 0]).secondsLeft == nil)
    }

    @Test func theShelfKeepsEveryPlace() throws {
        var shelf = BookShelf()
        shelf.put(shelved([100], at: 10))
        shelf.put(shelved([100], at: 20))
        #expect(shelf.books.count == 1)
        #expect(shelf.latest?.place.seconds == 20)
        let back = try JSONDecoder().decode(BookShelf.self, from: JSONEncoder().encode(shelf))
        #expect(back == shelf)
        shelf.remove(id: "b")
        #expect(shelf.latest == nil)
    }
}
