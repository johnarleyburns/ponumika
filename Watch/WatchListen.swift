import AVFoundation
import MediaPlayer
import Observation
import PonumikaCore
import SwiftUI
import WatchConnectivity
import WatchKit

/// Books, episodes and your music on the Watch itself, for going out without the iPhone.
/// The iPhone sends the list; the Watch downloads the sound in the background and keeps
/// it beside the app, not in it. Your place goes back to the iPhone.
@MainActor @Observable
final class WatchListen {
    static let shared = WatchListen()

    private(set) var shelf = BookShelf()
    private(set) var current: ShelvedBook?
    private(set) var isPlaying = false
    private(set) var isLoading = false
    private(set) var message: String?
    /// Files that are here.
    private(set) var files: Set<String> = []
    /// Files that could not be fetched; tried again when the app opens.
    private(set) var failed: Set<String> = []

    @ObservationIgnored private var player: AVPlayer?
    @ObservationIgnored private var ticker: Task<Void, Never>?
    @ObservationIgnored private var lastSaved = Date.distantPast
    @ObservationIgnored private var commandsReady = false
    @ObservationIgnored private var startedByActivity = false
    /// Goes up with every start and pause, so an older start that is still waiting for headphones gives way.
    @ObservationIgnored private var generation = 0

    nonisolated static var folder: URL {
        let base = (try? FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                                 appropriateFor: nil, create: true)) ?? FileManager.default.temporaryDirectory
        return base.appendingPathComponent("listen", isDirectory: true)
    }
    private var url: URL { Self.folder.deletingLastPathComponent().appendingPathComponent("listen.json") }

    private init() {
        var folder = Self.folder
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        var values = URLResourceValues()
        values.isExcludedFromBackup = true // it can all be fetched again
        try? folder.setResourceValues(values)
        if let data = try? Data(contentsOf: url) {
            if let loaded = try? JSONDecoder().decode(BookShelf.self, from: data) {
                shelf = loaded
            } else {
                // Kept under another name, never overwritten.
                try? FileManager.default.moveItem(at: url, to: url.deletingLastPathComponent()
                    .appendingPathComponent("listen.unreadable-\(Int(Date().timeIntervalSince1970)).json"))
            }
        }
        look()
    }

    /// Looks at what is here now.
    func look() {
        files = Set((try? FileManager.default.contentsOfDirectory(atPath: Self.folder.path)) ?? [])
    }

    // MARK: From the iPhone

    func receive(_ item: ShelvedBook) {
        let old = shelf.book(id: item.id)
        shelf.receive(item)
        if current?.id == item.id, !isPlaying { current = shelf.book(id: item.id); player?.replaceCurrentItem(with: nil) }
        write()
        drop(old?.chapters ?? [])
        fetch()
    }

    func adopt(_ update: HeardUpdate) {
        guard !(isPlaying && current?.id == update.id), shelf.adopt(update) else { return }
        write()
        if current?.id == update.id { current = shelf.book(id: update.id); player?.replaceCurrentItem(with: nil) }
        fetch()
    }

    /// Takes an item and its files off the Watch. Only when asked, here or on the iPhone.
    /// The iPhone keeps your place.
    func remove(id: String, tellPhone: Bool) {
        guard let item = shelf.book(id: id) else { return }
        if current?.id == id {
            pause()
            player?.replaceCurrentItem(with: nil)
            current = nil
            MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
        }
        sendPlace(shelf.book(id: id) ?? item)
        shelf.remove(id: id)
        write()
        drop(item.chapters)
        if tellPhone, WCSession.default.activationState == .activated {
            WCSession.default.transferUserInfo(["watchAudioGone": id])
        }
    }

    // MARK: Files

    /// Starts what is missing. Safe to call often.
    func fetch() {
        look()
        let wanted = shelf.newestFirst.flatMap { $0.partsAhead() }.filter { !WatchAudio.isOwnFile($0.url) }
        Task {
            let running = Set(await WatchDownloads.session.allTasks.compactMap(\.taskDescription))
            var started = running
            for part in wanted {
                let name = WatchAudio.fileName(part.url)
                guard !files.contains(name), !started.contains(name) else { continue }
                started.insert(name)
                failed.remove(name)
                let task = WatchDownloads.session.downloadTask(with: part.url)
                task.taskDescription = name
                task.resume()
            }
        }
    }

    func arrived(_ name: String) {
        failed.remove(name)
        look()
    }

    func didFail(_ name: String) { failed.insert(name) }

    /// Deletes the files of these parts unless something here still uses them.
    private func drop(_ parts: some Sequence<BookChapter>) {
        let used = shelf.filesInUse
        for part in parts {
            let name = WatchAudio.fileName(part.url)
            if !used.contains(name) { try? FileManager.default.removeItem(at: Self.folder.appendingPathComponent(name)) }
        }
        look()
    }

    /// How many of the parts to have here are here.
    func ready(_ b: ShelvedBook) -> (here: Int, of: Int) {
        let parts = b.partsAhead()
        return (parts.filter { files.contains(WatchAudio.fileName($0.url)) }.count, parts.count)
    }

    // MARK: Playing

    func startForActivity() {
        guard UserDefaults.standard.bool(forKey: "listen.auto"), !isPlaying else { return }
        guard let b = current ?? shelf.newestFirst.first(where: { $0.finishedAt == nil }) else { return }
        startedByActivity = true
        play(b)
    }

    func endForActivity() {
        if startedByActivity { pause() }
        startedByActivity = false
    }

    func play(_ item: ShelvedBook) {
        guard !item.chapters.isEmpty else { return }
        if current?.id == item.id, isPlaying { return }
        rememberPlace()
        var b = item
        if !b.chapters.indices.contains(b.place.chapter) || b.finishedAt != nil { b.place = BookPlace() }
        b.heardAt = Date()
        b.finishedAt = nil
        current = b
        save()
        load()
    }

    func toggle() {
        if isPlaying { pause() } else if let current { play(current) }
    }

    private func load() {
        guard let b = current else { return }
        generation += 1
        let mine = generation
        message = nil
        isPlaying = true
        isLoading = true
        Task {
            // Long listening goes to headphones; the system asks which when none are connected.
            do {
                let session = AVAudioSession.sharedInstance()
                try session.setCategory(.playback, mode: b.book.kind == .music ? .default : .spokenAudio,
                                        policy: .longFormAudio, options: [])
                _ = try await session.activate(options: [])
            } catch {
                guard mine == generation else { return }
                pause()
                message = "No headphones were chosen."
                return
            }
            guard mine == generation else { return }
            begin(b)
        }
    }

    private func begin(_ b: ShelvedBook) {
        let address = b.chapters[b.place.chapter].url
        let name = WatchAudio.fileName(address)
        let isHere = files.contains(name)
        guard isHere || !WatchAudio.isOwnFile(address) else {
            // One of your own songs that has not arrived: the next one that has.
            let order = Array(b.chapters.indices)
            let after = order[b.place.chapter...] + order[..<b.place.chapter]
            if b.book.kind == .music, let i = after.first(where: { files.contains(WatchAudio.fileName(b.chapters[$0].url)) }) { return go(to: i) }
            pause()
            message = b.book.kind == .music ? "Your songs are still on their way from the iPhone."
                : "This part is not here yet. Open the book on the iPhone and choose Send again."
            return
        }
        let item = AVPlayerItem(url: isHere ? Self.folder.appendingPathComponent(name) : address)
        item.audioTimePitchAlgorithm = .timeDomain
        let p = player ?? AVPlayer()
        // A file that is here has no network to wait for; waiting left Voxglass silent.
        p.automaticallyWaitsToMinimizeStalling = !isHere
        p.replaceCurrentItem(with: item)
        p.seek(to: CMTime(seconds: b.place.seconds, preferredTimescale: 600), toleranceBefore: .zero, toleranceAfter: .zero)
        p.defaultRate = Float(b.speed)
        player = p
        p.play()
        setUpCommands(music: b.book.kind == .music)
        startTicker()
        updateNowPlaying()
    }

    func pause() {
        generation += 1
        player?.pause()
        rememberPlace()
        isPlaying = false
        isLoading = false
        ticker?.cancel()
        ticker = nil
        updateNowPlaying()
        if let current { sendPlace(current) }
    }

    func skip(_ seconds: Double) {
        rememberPlace()
        guard var b = current else { return }
        let place = b.place(movedBy: seconds)
        if place.chapter == b.place.chapter, player?.currentItem?.status == .readyToPlay {
            b.place = place
            current = b
            save()
            player?.seek(to: CMTime(seconds: place.seconds, preferredTimescale: 600), toleranceBefore: .zero, toleranceAfter: .zero)
            updateNowPlaying()
        } else {
            go(to: place.chapter, seconds: place.seconds)
        }
    }

    func next() {
        guard let b = current else { return }
        if b.place.chapter + 1 < b.chapters.count {
            go(to: b.place.chapter + 1)
        } else if b.book.kind == .music {
            go(to: 0) // an activity can outlast the list
        }
    }

    private func go(to chapter: Int, seconds: Double = 0) {
        guard var b = current, b.chapters.indices.contains(chapter) else { return }
        let goesOn = isPlaying
        b.place = BookPlace(chapter: chapter, seconds: seconds)
        b.heardAt = Date()
        current = b
        player?.pause()
        player?.replaceCurrentItem(with: nil)
        save()
        if b.book.kind != .music {
            drop(b.chapters.prefix(max(0, chapter - 1)))
            fetch()
        }
        if goesOn { load() }
    }

    // MARK: Place

    private func save() {
        guard let current else { return }
        shelf.put(current)
        write()
    }

    private func write() {
        lastSaved = Date()
        do { try JSONEncoder().encode(shelf).write(to: url, options: .atomic) }
        catch { message = "Could not save your place." }
    }

    private func rememberPlace() {
        guard var b = current, let player, player.currentItem?.status == .readyToPlay, !isLoading else { return }
        let t = player.currentTime().seconds
        guard t.isFinite, t >= 0 else { return }
        if isPlaying { b.heardAt = Date() }
        b.place.seconds = t
        current = b
        save()
    }

    private func sendPlace(_ b: ShelvedBook) {
        guard b.book.kind != .music, WCSession.default.activationState == .activated,
              let data = try? JSONEncoder().encode(HeardUpdate(b)) else { return }
        WCSession.default.transferUserInfo(["heard": data])
        var sent = UserDefaults.standard.dictionary(forKey: "listen.sent") as? [String: Double] ?? [:]
        sent[b.id] = b.heardAt.timeIntervalSince1970
        UserDefaults.standard.set(sent, forKey: "listen.sent")
    }

    /// Places the iPhone has not been told, for when the app was closed while playing.
    func sendWaitingPlaces() {
        let sent = UserDefaults.standard.dictionary(forKey: "listen.sent") as? [String: Double] ?? [:]
        for b in shelf.books where b.id != current?.id || !isPlaying {
            if let last = sent[b.id] ?? (b.place == BookPlace() ? nil : 0), b.heardAt.timeIntervalSince1970 > last { sendPlace(b) }
        }
    }

    // MARK: Every second while playing

    private func startTicker() {
        ticker?.cancel()
        ticker = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                guard let self, !Task.isCancelled else { return }
                self.tick()
            }
        }
    }

    private func tick() {
        guard let player, let item = player.currentItem, var b = current else { return }
        if item.status == .failed {
            pause()
            message = "This cannot be played now. It may not be downloaded yet."
            return
        }
        let now = player.currentTime().seconds
        let length = item.duration.seconds
        if player.timeControlStatus == .playing, isLoading {
            if now < b.place.seconds - 2, !(length.isFinite && b.place.seconds >= length) {
                player.seek(to: CMTime(seconds: b.place.seconds, preferredTimescale: 600))
            } else {
                isLoading = false
                updateNowPlaying()
            }
        }
        if length.isFinite, length > 0, now >= length - 0.5, player.timeControlStatus != .playing { return partEnded() }
        if player.timeControlStatus == .paused, !isLoading { return pause() } // a call, or headphones taken out
        if !isLoading, now.isFinite {
            b.place.seconds = now
            current = b
            if Date().timeIntervalSince(lastSaved) > 5 { rememberPlace() }
        }
    }

    private func partEnded() {
        guard var b = current else { return }
        if b.book.kind == .music || b.place.chapter + 1 < b.chapters.count { return next() }
        pause()
        b.finish(at: Date())
        current = b
        save()
        sendPlace(b)
        message = "The end."
    }

    // MARK: Now Playing and headphones

    private func setUpCommands(music: Bool) {
        let c = MPRemoteCommandCenter.shared()
        c.skipForwardCommand.isEnabled = !music
        c.skipBackwardCommand.isEnabled = !music
        c.nextTrackCommand.isEnabled = music
        guard !commandsReady else { return }
        commandsReady = true
        c.skipForwardCommand.preferredIntervals = [15]
        c.skipBackwardCommand.preferredIntervals = [15]
        c.playCommand.addTarget { @Sendable _ in
            Task { @MainActor in if !WatchListen.shared.isPlaying { WatchListen.shared.toggle() } }
            return .success
        }
        c.pauseCommand.addTarget { @Sendable _ in
            Task { @MainActor in if WatchListen.shared.isPlaying { WatchListen.shared.toggle() } }
            return .success
        }
        c.togglePlayPauseCommand.addTarget { @Sendable _ in
            Task { @MainActor in WatchListen.shared.toggle() }
            return .success
        }
        c.skipForwardCommand.addTarget { @Sendable _ in
            Task { @MainActor in WatchListen.shared.skip(15) }
            return .success
        }
        c.skipBackwardCommand.addTarget { @Sendable _ in
            Task { @MainActor in WatchListen.shared.skip(-15) }
            return .success
        }
        c.nextTrackCommand.addTarget { @Sendable _ in
            Task { @MainActor in WatchListen.shared.next() }
            return .success
        }
    }

    private func updateNowPlaying() {
        guard let b = current, b.chapters.indices.contains(b.place.chapter) else { return }
        let chapter = b.chapters[b.place.chapter]
        var info: [String: Any] = [
            MPMediaItemPropertyTitle: chapter.title,
            MPMediaItemPropertyAlbumTitle: b.book.title,
            MPMediaItemPropertyArtist: b.book.author.isEmpty ? b.book.title : b.book.author,
            MPNowPlayingInfoPropertyElapsedPlaybackTime: b.place.seconds,
            MPNowPlayingInfoPropertyPlaybackRate: isPlaying && !isLoading ? b.speed : 0
        ]
        if chapter.seconds > 0 { info[MPMediaItemPropertyPlaybackDuration] = Double(chapter.seconds) }
        MPNowPlayingInfoCenter.default().nowPlayingInfo = info
    }
}

/// Downloads that go on while the Watch sleeps.
final class WatchDownloads: NSObject, URLSessionDownloadDelegate, Sendable {
    static let sessionID = "guru.parso.ponumika.listen"
    static let session: URLSession = {
        let c = URLSessionConfiguration.background(withIdentifier: sessionID)
        c.sessionSendsLaunchEvents = true
        // Hours of sound would surprise you on a mobile plan.
        c.allowsCellularAccess = false
        return URLSession(configuration: c, delegate: WatchDownloads(), delegateQueue: nil)
    }()

    /// The system deletes the file when this returns, so it is moved first.
    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didFinishDownloadingTo location: URL) {
        guard let name = downloadTask.taskDescription else { return }
        let good = (downloadTask.response as? HTTPURLResponse)?.statusCode == 200 && Self.keep(location, as: name)
        Task { @MainActor in
            if good { WatchListen.shared.arrived(name) } else { WatchListen.shared.didFail(name) }
        }
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        guard error != nil, let name = task.taskDescription else { return }
        Task { @MainActor in WatchListen.shared.didFail(name) }
    }

    func urlSessionDidFinishEvents(forBackgroundURLSession session: URLSession) {
        Task { @MainActor in WatchDelegate.finishDownloads() }
    }

    static func keep(_ file: URL, as name: String) -> Bool {
        let fm = FileManager.default
        try? fm.createDirectory(at: WatchListen.folder, withIntermediateDirectories: true)
        let place = WatchListen.folder.appendingPathComponent((name as NSString).lastPathComponent)
        try? fm.removeItem(at: place)
        return (try? fm.moveItem(at: file, to: place)) != nil
    }
}

/// Listen: what is on the Watch. One swipe to the left is Apple's Now Playing, which also
/// controls what plays on the iPhone.
struct WatchListenPage: View {
    @State private var listen = WatchListen.shared
    @State private var page = 0
    @AppStorage("listen.auto") private var auto = false

    var body: some View {
        TabView(selection: $page) {
            list.tag(0)
            NowPlayingView().tag(1)
        }
        .tabViewStyle(.page)
        .navigationBarBackButtonHidden(true)
        .onAppear { listen.fetch() }
    }

    private var list: some View {
        WatchPlanShell(title: "Listen") { tk in
            WatchRow("Now playing", detail: "Also on the iPhone", tk) { page = 1 }
            if let message = listen.message { Text(message).font(tk.caption).foregroundStyle(tk.caution) }
            if listen.shelf.books.isEmpty {
                Text("Nothing on the Watch yet. On the iPhone, open a book, an episode or your music and choose Send to Watch.")
                    .font(tk.caption).foregroundStyle(.secondary)
            }
            ForEach(listen.shelf.newestFirst) { b in
                WatchRow(b.book.title, detail: detail(b), chevron: false, tk) {
                    listen.play(b)
                    page = 1
                }
            }
            if !listen.shelf.books.isEmpty {
                Toggle("Play when an activity starts", isOn: $auto)
                    .font(tk.body)
                    .padding(.horizontal, Space.s3)
                    .frame(minHeight: tk.tapTarget)
                    .background(Color.secondary.opacity(0.2), in: RoundedRectangle(cornerRadius: tk.controlRadius, style: .continuous))
                NavigationLink { WatchListenRemove() } label: { WatchRowLabel(title: "Remove from Watch", tokens: tk) }
                    .buttonStyle(.plain)
            }
        }
    }

    private func detail(_ b: ShelvedBook) -> String {
        if b.finishedAt != nil { return "Finished" }
        let r = listen.ready(b)
        let state = r.here == r.of ? "Ready" : "\(r.here) of \(r.of) here"
        if b.book.kind == .music { return "\(b.chapters.count) songs · \(state)" }
        return b.chapters.count > 1 ? "Part \(b.place.chapter + 1) of \(b.chapters.count) · \(state)" : state
    }
}

private struct WatchListenRemove: View {
    @State private var listen = WatchListen.shared
    @State private var removing: ShelvedBook?

    var body: some View {
        WatchPlanShell(title: "Remove") { tk in
            if listen.shelf.books.isEmpty { Text("Nothing on the Watch.").font(tk.caption).foregroundStyle(.secondary) }
            ForEach(listen.shelf.newestFirst) { b in
                WatchRow(b.book.title, chevron: false, tk) { removing = b }
            }
        }
        .confirmationDialog("Remove \(removing?.book.title ?? "") from the Watch?",
                            isPresented: Binding(get: { removing != nil }, set: { if !$0 { removing = nil } }),
                            titleVisibility: .visible) {
            Button("Remove", role: .destructive) { if let removing { listen.remove(id: removing.id, tellPhone: true) } }
            Button("Cancel", role: .cancel) {}
        }
    }
}
