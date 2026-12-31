import Foundation
import Testing
@testable import PonumikaCore

@Suite struct ArchiveMusicTests {
    @Test func rightsAllowOnlyPublicDomainCC0AndPlainBY() {
        #expect(ArchiveMusic.isPermitted(licenseURL: "https://creativecommons.org/publicdomain/zero/1.0/", rights: nil))
        #expect(ArchiveMusic.isPermitted(licenseURL: "http://creativecommons.org/publicdomain/mark/1.0/", rights: nil))
        #expect(ArchiveMusic.isPermitted(licenseURL: "https://creativecommons.org/licenses/by/4.0/", rights: nil))
        #expect(ArchiveMusic.isPermitted(licenseURL: nil, rights: "Public domain"))
        #expect(!ArchiveMusic.isPermitted(licenseURL: "https://creativecommons.org/licenses/by-nc/4.0/", rights: nil))
        #expect(!ArchiveMusic.isPermitted(licenseURL: "https://creativecommons.org/licenses/by-sa/4.0/", rights: nil))
        #expect(!ArchiveMusic.isPermitted(licenseURL: "https://creativecommons.org/licenses/by-nd/4.0/", rights: nil))
        #expect(!ArchiveMusic.isPermitted(licenseURL: nil, rights: nil))
    }

    @Test func searchResultsAreFilteredAndHandleListFields() throws {
        let json = """
        {"response":{"docs":[
          {"identifier":"a1","title":"Calm","creator":["Ann","Bob"],"licenseurl":"https://creativecommons.org/licenses/by/4.0/"},
          {"identifier":"b2","title":"Noncommercial","licenseurl":"https://creativecommons.org/licenses/by-nc/4.0/"},
          {"identifier":"c3","title":"Free","rights":"Public domain"},
          {"identifier":"d4","title":"Unknown"}
        ]}}
        """.data(using: .utf8)!
        let t = try ArchiveMusic.tracks(fromSearch: json)
        #expect(t.map(\.id) == ["a1", "c3"])
        #expect(t[0].creator == "Ann")
        #expect(t[0].credit == "Calm by Ann, CC BY")
        #expect(t[1].credit == "Free, Public domain")
    }

    @Test func mp3URLIsTheFirstMP3File() {
        let json = """
        {"files":[{"name":"cover.jpg","format":"JPEG"},{"name":"01 Calm Track.mp3","format":"VBR MP3"},{"name":"b.mp3","format":"VBR MP3"}]}
        """.data(using: .utf8)!
        let url = ArchiveMusic.mp3URL(fromMetadata: json, id: "a1")
        #expect(url?.absoluteString == "https://archive.org/download/a1/01%20Calm%20Track.mp3")
        #expect(ArchiveMusic.mp3URL(fromMetadata: "{}".data(using: .utf8)!, id: "x") == nil)
    }

    @Test func styleFollowsTheActivity() {
        #expect(MusicStyle.defaultStyle(for: "med") == .gentle)
        #expect(MusicStyle.defaultStyle(for: "run") == .upbeat)
        #expect(MusicStyle.defaultStyle(for: "study") == .focus)
    }

    @Test func searchURLIsArchiveOrgOnly() {
        let u = ArchiveMusic.searchURL(style: .gentle)
        #expect(u.host == "archive.org")
        #expect(u.absoluteString.contains("mediatype:audio") || u.absoluteString.contains("mediatype%3Aaudio"))
    }
}
