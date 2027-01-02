import Foundation
import Testing
@testable import PonumikaCore

@Suite struct ReadAloudTests {
    private func file(_ body: String, head: String = "Language: English") -> String {
        "The Project Gutenberg eBook of X\r\n\(head)\r\n\r\n*** START OF THE PROJECT GUTENBERG EBOOK X ***\r\n\(body)\r\n*** END OF THE PROJECT GUTENBERG EBOOK X ***\r\nLicense."
    }

    @Test func onlyTheBookItself() throws {
        let t = try #require(ReadingText(gutenberg: file("[Illustration:\n\n [_Copyright_] x]\n\nAlice was _very_\ntired. She sat.\n\n* * *\n\nEnd.")))
        #expect(t.paragraphs == [["Alice was very tired.", "She sat."], ["End."]])
        #expect(t.language == "en")
        #expect(t.starts == [0, 2])
        #expect(t.count == 3)
        #expect(t.sentence(2) == "End.")
        #expect(t.sentence(3) == nil)
        #expect(t.paragraph(of: 1) == 0)
        #expect(t.paragraph(of: 2) == 1)
    }

    @Test func copyrightedTextsAreRefused() {
        #expect(ReadingText(gutenberg: file("Text.", head: "*** This is a COPYRIGHTED Project Gutenberg eBook. ***")) == nil)
        #expect(ReadingText(gutenberg: "An error page") == nil)
    }

    @Test func sentencesEndWhereTheyShould() {
        #expect(ReadingText.sentences("“Oh dear! Oh dear!” said Mr. Darcy. “Is it so?” she asked. J. R. Smith left.")
            == ["“Oh dear!", "Oh dear!” said Mr. Darcy.", "“Is it so?” she asked.", "J. R. Smith left."])
        #expect(ReadingText.sentences("No end") == ["No end"])
        #expect(ReadingText.sentences("It cost 3.50 then… And more.") == ["It cost 3.50 then…", "And more."])
        #expect(ReadingText.sentences("一。二！三") == ["一。", "二！", "三"])
    }

    @Test func verseKeepsItsLines() {
        #expect(ReadingText.paragraphs("  How doth the little\n    crocodile") == [["How doth the little\ncrocodile"]])
        #expect(ReadingText.paragraphs(" XI.    Who Stole?\n XII.   Evidence") == [["XI. Who Stole?\n", "XII. Evidence"]])
    }

    @Test func searchAnswer() {
        let xml = """
        <?xml version="1.0"?><feed xmlns="http://www.w3.org/2005/Atom"><title>Books</title>
        <entry><id>https://www.gutenberg.org/ebooks/authors/search.opds/?query=a</id><title>Authors</title><content type="text">1</content></entry>
        <entry><id>https://www.gutenberg.org/ebooks/11.opds</id><title>Alice &amp; Co</title><content type="text">Lewis Carroll</content></entry></feed>
        """
        #expect(Gutenberg.books(fromSearch: Data(xml.utf8)) == [ReadingBook(id: 11, title: "Alice & Co", author: "Lewis Carroll")])
        #expect(Gutenberg.searchURL("sherlock holmes").absoluteString == "https://www.gutenberg.org/ebooks/search.opds/?query=sherlock%20holmes")
        #expect(Gutenberg.searchURL(" ").absoluteString.hasSuffix("?sort_order=downloads"))
    }

    @Test func progress() {
        var p = ReadingPlace(book: ReadingBook(id: 1, title: "", author: ""), of: 200, readAt: Date())
        #expect(p.progress == "At the start")
        p.sentence = 1
        #expect(p.progress == "1%")
        p.sentence = 100
        #expect(p.progress == "50%")
        p.finishedAt = Date()
        #expect(p.progress == "Heard")
    }
}
