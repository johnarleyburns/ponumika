import Foundation
import Testing
@testable import PonumikaCore

@Suite struct WatchAudioTests {
    private let t0 = Date(timeIntervalSince1970: 1_000)

    private func book(_ lengths: [Int], chapter: Int = 0, at seconds: Double = 0, heard: TimeInterval = 0) -> ShelvedBook {
        var b = ShelvedBook(book: Audiobook(id: "b", title: "B", author: "A"),
                            chapters: lengths.enumerated().map { BookChapter(title: "\($0.offset)", url: URL(string: "https://archive.org/\($0.offset).mp3")!, seconds: $0.element) },
                            heardAt: t0.addingTimeInterval(heard))
        b.place = BookPlace(chapter: chapter, seconds: seconds)
        return b
    }

    @Test func fileNamesAreStableAndSafe() {
        let a = URL(string: "https://archive.org/download/x/a%20b.mp3?x=../../y")!
        #expect(WatchAudio.fileName(a) == WatchAudio.fileName(a))
        #expect(WatchAudio.fileName(a) != WatchAudio.fileName(URL(string: "https://archive.org/download/x/c.mp3")!))
        #expect(!WatchAudio.fileName(a).contains("/"))
        #expect(WatchAudio.fileName(a).hasSuffix(".mp3"))
        #expect(WatchAudio.fileName(URL(string: "https://x.org/play.php")!).hasSuffix(".mp3"))
        let own = WatchAudio.ownFileURL("1234.m4a")!
        #expect(WatchAudio.isOwnFile(own))
        #expect(WatchAudio.fileName(own) == "1234.m4a")
    }

    @Test func onlyThePartsAheadAreKept() {
        #expect(book([100, 100, 100, 100], chapter: 1).partsAhead(seconds: 150).map(\.title) == ["1", "2"])
        #expect(book([0, 0, 0]).partsAhead(seconds: 3_600).count == 2)
        #expect(book([100], chapter: 0).partsAhead(seconds: 10).count == 1)
        var done = book([100])
        done.finish(at: t0)
        #expect(done.partsAhead().isEmpty)
    }

    @Test func musicIsOneItem() {
        let songs = [Song(id: "1", title: "Mine", artist: "", source: .file(name: "1.m4a"), seconds: 60),
                     Song(id: "2", title: "Free", artist: "Ann", source: .archive(item: "x", url: URL(string: "https://archive.org/f.mp3"), license: URL(string: "https://creativecommons.org/licenses/by/4.0/"))),
                     Song(id: "3", title: "No address", artist: "", source: .archive(item: "y", url: nil, license: nil))]
        let item = WatchAudio.item(of: songs, title: "My music", at: t0)
        #expect(item.book.kind == .music)
        #expect(item.chapters.map(\.title) == ["Mine", "Free · Ann, CC BY, archive.org"])
        #expect(item.partsAhead().count == 2)
    }

    @Test func aLongBookFitsInOneMessage() throws {
        let long = ShelvedBook(book: Audiobook(id: "b", title: "B", author: "A"),
                               chapters: (1...400).map { BookChapter(title: "Chapter \($0), in which a good deal happens", url: URL(string: "https://archive.org/download/some_long_book_name_librivox/some_long_book_name_\($0)_author_64kb.mp3")!, seconds: 900 + $0) },
                               heardAt: t0)
        let data = try #require(WatchAudio.pack(long))
        #if canImport(Darwin)
        #expect(data.count < 50_000)
        #endif
        #expect(WatchAudio.unpack(data) == long)
        #expect(WatchAudio.unpack(Data("x".utf8)) == nil)
    }

    @Test func theLaterPlaceWinsBothWays() {
        var shelf = BookShelf(books: [book([100, 100], at: 10, heard: 10)])
        let older = shelf.adopt(HeardUpdate(book([100, 100], at: 90, heard: 5)))
        #expect(!older)
        let later = shelf.adopt(HeardUpdate(book([100, 100], chapter: 1, at: 50, heard: 20)))
        #expect(later)
        #expect(shelf.book(id: "b")?.place == BookPlace(chapter: 1, seconds: 50))
        let noSuchPart = shelf.adopt(HeardUpdate(book([100, 100, 100], chapter: 2, heard: 30)))
        #expect(!noSuchPart)
        // Sent again from an iPhone that is behind: the Watch keeps its place.
        shelf.receive(book([100, 100, 100], at: 10, heard: 10))
        #expect(shelf.book(id: "b")?.place.chapter == 1)
        #expect(shelf.book(id: "b")?.chapters.count == 3)
        shelf.receive(book([100, 100, 100], at: 70, heard: 99))
        #expect(shelf.book(id: "b")?.place == BookPlace(chapter: 0, seconds: 70))
    }

    @Test func heardPartsAreNoLongerInUse() {
        let b = book([1, 1, 1, 1], chapter: 2)
        let names = b.chapters.map { WatchAudio.fileName($0.url) }
        #expect(BookShelf(books: [b]).filesInUse == Set(names.dropFirst()))
    }
}
