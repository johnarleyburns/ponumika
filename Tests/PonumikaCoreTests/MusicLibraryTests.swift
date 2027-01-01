import Foundation
import Testing
@testable import PonumikaCore

@Suite struct MusicLibraryTests {
    private let item = IATrack(id: "calm", title: "Calm", creator: "Ann", licenseURL: URL(string: "https://creativecommons.org/licenses/by/4.0/"))

    @Test func everySongOfAnItemIsFoundOnce() {
        let data = Data("""
        {"files":[{"name":"02 - Two.mp3","format":"VBR MP3","title":"Two","length":"61.5"},{"name":"01_One.mp3","format":"VBR MP3"},
        {"name":"01_One_64kb.mp3","format":"64Kbps MP3"},{"name":"01_One.flac","format":"Flac"}]}
        """.utf8)
        let songs = ArchiveMusic.songs(fromMetadata: data, of: item)
        #expect(songs.map(\.title) == ["01 One", "Two"])
        #expect(songs[1].seconds == 61)
        #expect(songs[1].credit == "Ann, CC BY, archive.org")
        #expect(songs[1].pageURL?.absoluteString == "https://archive.org/details/calm")
    }

    @Test func searchAsksOnlyForFreeLicences() {
        let q = URLComponents(url: ArchiveMusic.searchURL(text: "bach: NOT (cello)"), resolvingAgainstBaseURL: false)?
            .queryItems?.first { $0.name == "q" }?.value ?? ""
        // A bare slash makes archive.org answer with an error instead of music.
        #expect(q.contains(#"licenseurl:*creativecommons.org\/licenses\/by\/*"#))
        #expect(!q.replacingOccurrences(of: #"\/"#, with: "").contains("/"))
        #expect(q.contains("collection:(netlabels OR freemusicarchive)"))
        #expect(q.hasSuffix("(title:(bach AND cello) OR creator:(bach AND cello) OR subject:(bach AND cello))"))
    }

    @Test func addingAgainKeepsTheStar() throws {
        var lib = MusicLibrary()
        let a = Song(id: "a", title: "Éclair 10", artist: "Bo", source: .file(name: "a.m4a"))
        let b = Song(id: "b", title: "Eclair 9", artist: "", source: .file(name: "b.m4a"))
        lib.add([a, b])
        lib.toggleFavorite(id: "a")
        lib.add([a])
        #expect(lib.songs.count == 2)
        #expect(lib.list(favoritesOnly: true).map(\.id) == ["a"])
        #expect(lib.list().map(\.id) == ["b", "a"])
        #expect(lib.list(matching: "eclair bo").map(\.id) == ["a"])
        #expect(b.credit == "Your file")
        let back = try JSONDecoder().decode(MusicLibrary.self, from: JSONEncoder().encode(lib))
        #expect(back == lib)
        lib.remove(id: "a")
        #expect(!lib.contains("a"))
    }

    @Test func everyPickIsFreeAndListedOnce() {
        var seen: Set<String> = []
        for style in MusicStyle.allCases {
            let albums = MusicPicks.albums(style)
            #expect(albums.count >= 6)
            for a in albums {
                #expect(ArchiveMusic.isPermitted(licenseURL: a.licenseURL?.absoluteString, rights: nil), "\(a.id)")
                #expect(!a.creator.isEmpty && seen.insert(a.id).inserted, "\(a.id)")
            }
        }
        #expect(!MusicPicks.isFullSong(Song(id: "a", title: "", artist: "", source: .file(name: "a"), seconds: 20)))
        #expect(MusicPicks.isFullSong(Song(id: "a", title: "", artist: "", source: .file(name: "a"))))
    }
}
