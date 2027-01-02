import AVFoundation
import Observation
import PonumikaCore
import SwiftUI

/// Where spoken sound is on this iPhone: your own files, and what you downloaded.
enum BookFiles {
    private static func folder(_ name: String) -> URL {
        let base = (try? FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                                 appropriateFor: nil, create: true)) ?? FileManager.default.temporaryDirectory
        return base.appendingPathComponent(name, isDirectory: true)
    }
    static var own: URL { folder("books") }
    static var downloads: URL { folder("downloads") }

    /// The file for an address, when it is here.
    static func local(_ url: URL) -> URL? {
        let name = WatchAudio.fileName(url)
        let places = WatchAudio.isOwnFile(url) ? [own, folder("music")] : [downloads]
        return places.map { $0.appendingPathComponent(name) }.first { FileManager.default.fileExists(atPath: $0.path) }
    }

    /// Copies your files in as one book, a part for each file in the order of their names.
    /// Nil when one of them cannot be played; then nothing is kept.
    static func importBook(_ files: [URL]) async -> ShelvedBook? {
        let own = own
        return await Task.detached(priority: .userInitiated) { () -> ShelvedBook? in
            var copies: [URL] = []
            var parts: [BookChapter] = []
            var marks: [Bookmark] = []
            var album = "", author = ""
            do {
                try FileManager.default.createDirectory(at: own, withIntermediateDirectories: true)
                for file in files.sorted(by: { $0.lastPathComponent.localizedStandardCompare($1.lastPathComponent) == .orderedAscending }) {
                    let scoped = file.startAccessingSecurityScopedResource()
                    defer { if scoped { file.stopAccessingSecurityScopedResource() } }
                    let name = UUID().uuidString + "." + (file.pathExtension.isEmpty ? "mp3" : file.pathExtension.lowercased())
                    let copy = own.appendingPathComponent(name)
                    try FileManager.default.copyItem(at: file, to: copy)
                    copies.append(copy)
                    let asset = AVURLAsset(url: copy)
                    guard try await asset.load(.isPlayable), let address = WatchAudio.ownFileURL(name) else {
                        throw CocoaError(.fileReadUnsupportedScheme)
                    }
                    var title = ""
                    for item in try await asset.load(.commonMetadata) {
                        let value = try await item.load(.stringValue) ?? ""
                        if item.commonKey == .commonKeyTitle { title = value }
                        if item.commonKey == .commonKeyAlbumName, album.isEmpty { album = value }
                        if item.commonKey == .commonKeyArtist, author.isEmpty { author = value }
                    }
                    let length = try await asset.load(.duration).seconds
                    let plain = file.deletingPathExtension().lastPathComponent
                    // Chapters named inside the file, as most M4B books have.
                    for group in (try? await asset.loadChapterMetadataGroups(bestMatchingPreferredLanguages: Locale.preferredLanguages)) ?? [] {
                        guard let item = group.items.first(where: { $0.commonKey == .commonKeyTitle }),
                              let chapter = try? await item.load(.stringValue) else { continue }
                        marks.append(Bookmark(place: BookPlace(chapter: parts.count, seconds: max(0, group.timeRange.start.seconds)),
                                              note: chapter, kind: .chapter))
                    }
                    parts.append(BookChapter(title: title.isEmpty ? plain : title, url: address, seconds: length.isFinite ? Int(length) : 0))
                }
                guard let first = parts.first else { return nil }
                let book = Audiobook(id: Audiobook.ownPrefix + UUID().uuidString, title: album.isEmpty ? first.title : album, author: author)
                var b = ShelvedBook(book: book, chapters: parts, heardAt: Date())
                marks.forEach { b.add($0) }
                return b
            } catch {
                copies.forEach { try? FileManager.default.removeItem(at: $0) }
                return nil
            }
        }.value
    }

    /// Deletes the app's copies of your files. Your originals are not touched.
    static func deleteCopies(of b: ShelvedBook) {
        guard b.book.isOwn else { return }
        for c in b.chapters where WatchAudio.isOwnFile(c.url) {
            try? FileManager.default.removeItem(at: own.appendingPathComponent(WatchAudio.fileName(c.url)))
        }
    }
}

/// Books and episodes kept on the iPhone for when there is no connection. Goes on in the
/// background; what fails is tried again the next time the app opens.
@MainActor @Observable
final class Downloads {
    static let shared = Downloads()
    /// What you asked for, by book or episode.
    private(set) var wanted: [String: [URL]] = [:]
    private(set) var files: Set<String> = []
    private(set) var failed: Set<String> = []
    @ObservationIgnored fileprivate var eventsDone = false
    private var url: URL { BookFiles.downloads.appendingPathComponent("wanted.json") }

    private init() {
        var folder = BookFiles.downloads
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        var values = URLResourceValues()
        values.isExcludedFromBackup = true // it can all be fetched again
        try? folder.setResourceValues(values)
        if let data = try? Data(contentsOf: url) { wanted = (try? JSONDecoder().decode([String: [URL]].self, from: data)) ?? [:] }
        look()
    }

    private func look() { files = Set((try? FileManager.default.contentsOfDirectory(atPath: BookFiles.downloads.path)) ?? []) }

    private func write() { try? JSONEncoder().encode(wanted).write(to: url, options: .atomic) }

    /// Nil when it was not asked for.
    func progress(_ id: String) -> (here: Int, of: Int, hasFailed: Bool)? {
        guard let list = wanted[id] else { return nil }
        let names = list.map(WatchAudio.fileName)
        return (names.count(where: files.contains), names.count, names.contains(where: failed.contains))
    }

    func add(_ id: String, _ chapters: [BookChapter]) {
        wanted[id] = chapters.map(\.url).filter { !WatchAudio.isOwnFile($0) }
        write()
        fetch()
    }

    /// Takes the files off the iPhone; the book and your place stay.
    func remove(_ id: String) {
        guard let list = wanted.removeValue(forKey: id) else { return }
        write()
        let kept = Set(wanted.values.flatMap { $0 }.map(WatchAudio.fileName))
        let gone = Set(list.map(WatchAudio.fileName)).subtracting(kept)
        for name in gone { try? FileManager.default.removeItem(at: BookFiles.downloads.appendingPathComponent(name)) }
        failed.subtract(gone)
        look()
        Task {
            for task in await PhoneDownloads.session.allTasks where gone.contains(task.taskDescription ?? "") { task.cancel() }
        }
    }

    /// Starts what is missing. Safe to call often.
    func fetch() {
        look()
        let list = wanted.values.flatMap { $0 }.filter { !files.contains(WatchAudio.fileName($0)) }
        guard !list.isEmpty else { return }
        let wifiOnly = UserDefaults.standard.object(forKey: "download.wifi") as? Bool ?? true
        Task {
            var started = Set(await PhoneDownloads.session.allTasks.compactMap(\.taskDescription))
            for url in list {
                let name = WatchAudio.fileName(url)
                guard started.insert(name).inserted else { continue }
                failed.remove(name)
                var request = URLRequest(url: url)
                request.allowsCellularAccess = !wifiOnly
                let task = PhoneDownloads.session.downloadTask(with: request)
                task.taskDescription = name
                task.resume()
            }
        }
    }

    fileprivate func arrived(_ name: String) { failed.remove(name); look() }
    fileprivate func didFail(_ name: String) { failed.insert(name) }

    /// The system woke the app because downloads finished: stays awake until they are filed.
    func finishInBackground() async {
        eventsDone = false
        _ = PhoneDownloads.session // connects to what was downloading
        for _ in 0..<40 where !eventsDone { try? await Task.sleep(for: .milliseconds(500)) }
    }
}

final class PhoneDownloads: NSObject, URLSessionDownloadDelegate, Sendable {
    static let sessionID = "guru.parso.ponumika.downloads"
    static let session: URLSession = {
        let c = URLSessionConfiguration.background(withIdentifier: sessionID)
        c.sessionSendsLaunchEvents = true
        return URLSession(configuration: c, delegate: PhoneDownloads(), delegateQueue: nil)
    }()

    /// The system deletes the file when this returns, so it is moved first.
    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didFinishDownloadingTo location: URL) {
        guard let name = downloadTask.taskDescription else { return }
        var good = (downloadTask.response as? HTTPURLResponse)?.statusCode == 200
        if good {
            let place = BookFiles.downloads.appendingPathComponent((name as NSString).lastPathComponent)
            try? FileManager.default.removeItem(at: place)
            good = (try? FileManager.default.moveItem(at: location, to: place)) != nil
        }
        let isGood = good
        Task { @MainActor in if isGood { Downloads.shared.arrived(name) } else { Downloads.shared.didFail(name) } }
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        guard let error, (error as? URLError)?.code != .cancelled, let name = task.taskDescription else { return }
        Task { @MainActor in Downloads.shared.didFail(name) }
    }

    func urlSessionDidFinishEvents(forBackgroundURLSession session: URLSession) {
        Task { @MainActor in Downloads.shared.eventsDone = true }
    }
}

/// Download, its progress, or remove the files again.
struct DownloadButton: View {
    let id: String
    let chapters: [BookChapter]
    @State private var downloads = Downloads.shared

    var body: some View {
        if let p = downloads.progress(id) {
            HStack {
                Label(p.here == p.of ? "Downloaded" : p.hasFailed ? "\(p.here) of \(p.of), some failed" : "Downloading, \(p.here) of \(p.of)",
                      systemImage: p.here == p.of ? "checkmark.circle" : p.hasFailed ? "exclamationmark.circle" : "arrow.down.circle")
                    .monospacedDigit()
                Spacer()
                Menu("Change") {
                    if p.hasFailed { Button("Try again") { downloads.fetch() } }
                    Button("Remove the download", role: .destructive) { downloads.remove(id) }
                }
            }
        } else {
            Button { downloads.add(id, chapters) } label: { Label("Download", systemImage: "arrow.down.circle") }
        }
    }
}
