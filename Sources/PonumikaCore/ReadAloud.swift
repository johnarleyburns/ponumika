import Foundation
#if canImport(FoundationXML)
import FoundationXML // tests on Linux
#endif

/// A book from Project Gutenberg, read aloud by a voice on the device.
public struct ReadingBook: Codable, Equatable, Hashable, Sendable, Identifiable {
    public let id: Int
    public let title: String
    public let author: String
    public init(id: Int, title: String, author: String) { self.id = id; self.title = title; self.author = author }

    public var pageURL: URL? { URL(string: "https://www.gutenberg.org/ebooks/\(id)") }
}

/// Finding books and their text at Project Gutenberg. Nothing is fetched until you look.
public enum Gutenberg {
    /// No words: the most downloaded.
    public static func searchURL(_ text: String) -> URL {
        var c = URLComponents(string: "https://www.gutenberg.org/ebooks/search.opds/")!
        let words = text.trimmingCharacters(in: .whitespacesAndNewlines)
        c.queryItems = [words.isEmpty ? URLQueryItem(name: "sort_order", value: "downloads") : URLQueryItem(name: "query", value: words)]
        return c.url!
    }

    public static func textURL(_ id: Int) -> URL { URL(string: "https://www.gutenberg.org/cache/epub/\(id)/pg\(id).txt")! }

    /// The books in a search answer; entries for authors and subjects are left out.
    public static func books(fromSearch data: Data) -> [ReadingBook] {
        let parser = XMLParser(data: data)
        let reader = Entries()
        parser.delegate = reader
        parser.parse()
        return reader.books
    }

    private final class Entries: NSObject, XMLParserDelegate {
        var books: [ReadingBook] = []
        private var field = ""
        private var values: [String: String] = [:]
        private var inEntry = false

        func parser(_ parser: XMLParser, didStartElement name: String, namespaceURI: String?, qualifiedName: String?,
                    attributes: [String: String]) {
            if name == "entry" { inEntry = true; values = [:] }
            field = name
        }
        func parser(_ parser: XMLParser, foundCharacters string: String) {
            if inEntry { values[field, default: ""] += string }
        }
        func parser(_ parser: XMLParser, didEndElement name: String, namespaceURI: String?, qualifiedName: String?) {
            field = ""
            guard name == "entry" else { return }
            inEntry = false
            func value(_ key: String) -> String { (values[key] ?? "").trimmingCharacters(in: .whitespacesAndNewlines) }
            let last = value("id").split(separator: "/").last ?? ""
            guard last.hasSuffix(".opds"), let id = Int(last.dropLast(5)), !value("title").isEmpty else { return }
            books.append(ReadingBook(id: id, title: value("title"), author: value("content")))
        }
    }
}

/// A book cut into paragraphs of sentences. A place is a sentence number.
public struct ReadingText: Equatable, Sendable {
    public let paragraphs: [[String]]
    /// The number of each paragraph's first sentence.
    public let starts: [Int]
    public let count: Int
    /// "en", or nil when the book does not say.
    public let language: String?

    public init(paragraphs: [[String]], language: String?) {
        self.paragraphs = paragraphs.filter { !$0.isEmpty }
        self.language = language
        var n = 0
        starts = self.paragraphs.map { p in defer { n += p.count }; return n }
        count = n
    }

    /// Nil when the file is not a public-domain Gutenberg text: a few there are still in copyright.
    public init?(gutenberg file: String) {
        let text = file.replacingOccurrences(of: "\r\n", with: "\n")
        guard let start = text.range(of: "*** START OF", options: .caseInsensitive),
              let body = text.range(of: "\n", range: start.upperBound..<text.endIndex) else { return nil }
        let head = text[..<start.lowerBound]
        guard !head.contains("COPYRIGHTED Project Gutenberg") else { return nil }
        let end = text.range(of: "*** END OF", options: [.caseInsensitive, .backwards])?.lowerBound ?? text.endIndex
        guard body.upperBound < end else { return nil }
        let name = head.split(separator: "\n").first { $0.hasPrefix("Language:") }?.dropFirst(9)
            .split(separator: ",").first.map { $0.trimmingCharacters(in: .whitespaces) }
        self.init(paragraphs: Self.paragraphs(String(text[body.upperBound..<end])), language: name.flatMap { Self.languages[$0] })
        guard count > 0 else { return nil }
    }

    private static let languages = ["English": "en", "Spanish": "es", "French": "fr", "German": "de", "Italian": "it",
                                    "Portuguese": "pt", "Dutch": "nl", "Finnish": "fi", "Swedish": "sv", "Danish": "da",
                                    "Norwegian": "nb", "Chinese": "zh", "Japanese": "ja", "Greek": "el", "Hungarian": "hu",
                                    "Polish": "pl", "Czech": "cs", "Russian": "ru", "Hebrew": "he", "Catalan": "ca"]

    static func paragraphs(_ body: String) -> [[String]] {
        // Picture notes and the underscores for italics are not for reading aloud.
        let clean = body
            .replacingOccurrences(of: #"\[Illustration(?:[^\[\]]|\[[^\[\]]*\])*\]"#, with: "", options: .regularExpression)
            .replacingOccurrences(of: "_", with: "")
        var out: [[String]] = []
        var lines: [Substring] = []
        func close() {
            defer { lines = [] }
            guard !lines.isEmpty else { return }
            // Verse and lists are indented: their lines stay lines.
            let isVerse = lines.count > 1 && lines.allSatisfy { $0.first == " " }
            let text = lines.map { $0.split(whereSeparator: \.isWhitespace).joined(separator: " ") }.joined(separator: isVerse ? "\n" : " ")
            guard text.contains(where: { $0.isLetter || $0.isNumber }) else { return }
            out.append(sentences(text))
        }
        for line in clean.split(separator: "\n", omittingEmptySubsequences: false) {
            if line.allSatisfy(\.isWhitespace) { close() } else { lines.append(line) }
        }
        close()
        return out
    }

    private static let titles: Set<String> = ["mr", "mrs", "ms", "dr", "st", "jr", "sr", "prof", "rev", "hon", "capt", "col",
                                              "gen", "lt", "sgt", "messrs", "mme", "mlle", "vol", "chap", "viz", "vs", "sig"]

    /// Cuts after . ! ? and …, with their closing quotes, when a new sentence starts.
    static func sentences(_ paragraph: String) -> [String] {
        let c = Array(paragraph)
        var out: [String] = []
        var from = 0
        var i = 0
        while i < c.count {
            guard ".!?…。！？".contains(c[i]) else { i += 1; continue }
            let mark = i
            var j = i + 1
            while j < c.count, ".!?…”’\"')]»。！？」』".contains(c[j]) { j += 1 }
            i = j
            let isWide = "。！？".contains(c[mark])
            guard j < c.count, isWide || c[j].isWhitespace else { continue }
            var next = j
            while next < c.count, c[next].isWhitespace { next += 1 }
            guard next < c.count else { break }
            // "said he" after a quoted question is the same sentence.
            if c[next].isLowercase { continue }
            if c[mark] == ".", j == mark + 1 {
                var w = mark
                while w > from, c[w - 1].isLetter { w -= 1 }
                let word = String(c[w..<mark])
                let isInitial = word.count == 1 && word != "I" && word.first!.isUppercase
                let isNumeral = word.count > 1 && word.allSatisfy { "IVXLC".contains($0) } // "CHAPTER XI. Title"
                if titles.contains(word.lowercased()) || isInitial || isNumeral { continue }
            }
            // In verse and lists the next sentence can start on its own line.
            out.append(String(c[from..<j]).trimmingCharacters(in: .whitespacesAndNewlines) + (c[j..<next].contains("\n") ? "\n" : ""))
            from = next
            i = next
        }
        let rest = String(c[min(from, c.count)...]).trimmingCharacters(in: .whitespacesAndNewlines)
        if !rest.isEmpty { out.append(rest) }
        return out
    }

    public func sentence(_ i: Int) -> String? {
        guard (0..<count).contains(i) else { return nil }
        let p = paragraph(of: i)
        return paragraphs[p][i - starts[p]]
    }

    /// The paragraph that holds a sentence.
    public func paragraph(of sentence: Int) -> Int {
        var low = 0, high = starts.count
        while high - low > 1 {
            let mid = (low + high) / 2
            if starts[mid] <= sentence { low = mid } else { high = mid }
        }
        return low
    }
}

/// A book you started, with your place.
public struct ReadingPlace: Codable, Equatable, Sendable, Identifiable {
    public var id: Int { book.id }
    public let book: ReadingBook
    public var sentence: Int
    public var of: Int
    public var readAt: Date
    public var finishedAt: Date?

    public init(book: ReadingBook, sentence: Int = 0, of: Int, readAt: Date) {
        self.book = book; self.sentence = sentence; self.of = of; self.readAt = readAt
    }

    /// "At the start", "34%" or "Heard".
    public var progress: String {
        if finishedAt != nil { return "Heard" }
        guard of > 0, sentence > 0 else { return "At the start" }
        return "\(max(1, min(99, sentence * 100 / of)))%"
    }
}
