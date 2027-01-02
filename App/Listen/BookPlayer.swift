import AVFoundation
import MediaPlayer
import Observation
import PonumikaCore

/// Plays an audiobook and always remembers where you are. Streams from archive.org, goes
/// on with the screen locked, and answers the lock screen and headphone buttons.
@MainActor @Observable
final class BookPlayer {
    static let shared = BookPlayer()

    private(set) var shelf = BookShelf()
    private(set) var current: ShelvedBook?
    private(set) var isPlaying = false
    private(set) var isLoading = false
    private(set) var message: String?
    /// When the sleep timer stops the book.
    private(set) var sleepAt: Date?

    @ObservationIgnored private var player: AVPlayer?
    @ObservationIgnored private var ticker: Task<Void, Never>?
    @ObservationIgnored private var lastSaved = Date.distantPast
    @ObservationIgnored private let url: URL

    private init() {
        let dir = (try? FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                                appropriateFor: nil, create: true)) ?? FileManager.default.temporaryDirectory
        url = dir.appendingPathComponent("audiobooks.json")
        guard let data = try? Data(contentsOf: url) else { return }
        if let loaded = try? JSONDecoder().decode(BookShelf.self, from: data) {
            shelf = loaded
        } else {
            // Kept under another name, never overwritten.
            let backup = dir.appendingPathComponent("audiobooks.unreadable-\(Int(Date().timeIntervalSince1970)).json")
            try? FileManager.default.moveItem(at: url, to: backup)
            message = "Your book list could not be read. It was kept as \(backup.lastPathComponent)."
        }
    }

    // MARK: Playing

    /// Goes on with the last book or the last episode. What is already loaded wins when
    /// it is of that kind.
    func resumeLatest(_ kind: Audiobook.Kind) {
        if let b = current, b.book.kind == kind, b.finishedAt == nil { play(b) }
        else if let b = shelf.latest(kind) { play(b) }
        else {
            if isPlaying { pause() }
            current = nil
            message = kind == .book ? "Choose a book first: More, Library, Audiobooks." : "Choose an episode first: More, Library, Podcasts."
        }
    }

    func play(_ book: ShelvedBook, at place: BookPlace? = nil) {
        guard !book.chapters.isEmpty else { message = "This has no sound that can be played."; return }
        rememberPlace()
        NowListening.quiet(except: .book)
        var b = book
        if let place { b.place = place }
        if !b.chapters.indices.contains(b.place.chapter) { b.place = BookPlace() }
        b.heardAt = Date()
        b.finishedAt = nil
        current = b
        save()
        message = nil
        load()
    }

    private func load() {
        guard let b = current else { return }
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio)
        try? AVAudioSession.sharedInstance().setActive(true)
        let address = b.chapters[b.place.chapter].url
        let file = BookFiles.local(address)
        if file == nil, WatchAudio.isOwnFile(address) {
            message = "The file of this part is missing. Remove the book and add it again."
            isPlaying = false
            return
        }
        let item = AVPlayerItem(url: file ?? address)
        item.audioTimePitchAlgorithm = .timeDomain // speech keeps its pitch at any speed
        let p = player ?? AVPlayer()
        p.replaceCurrentItem(with: item)
        p.seek(to: CMTime(seconds: b.place.seconds, preferredTimescale: 600), toleranceBefore: .zero, toleranceAfter: .zero)
        p.defaultRate = Float(b.speed)
        player = p
        p.play()
        isPlaying = true
        isLoading = true
        SoundPlayer.shared.leavesSessionAlone = true
        RemoteControls.shared.use(.book)
        startTicker()
        updateNowPlaying()
    }

    func toggle() { isPlaying ? pause() : resume() }

    func resume() {
        guard let current else { return }
        if current.finishedAt != nil { return play(current) }
        guard let player, let item = player.currentItem, item.status != .failed else { return load() }
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio)
        try? AVAudioSession.sharedInstance().setActive(true)
        NowListening.quiet(except: .book)
        RemoteControls.shared.use(.book)
        player.play()
        isPlaying = true
        SoundPlayer.shared.leavesSessionAlone = true
        startTicker()
        updateNowPlaying()
    }

    func pause() {
        player?.pause()
        rememberPlace()
        isPlaying = false
        isLoading = false
        SoundPlayer.shared.leavesSessionAlone = false
        sleepAt = nil
        ticker?.cancel()
        ticker = nil
        updateNowPlaying()
        if let current { WatchAudioLink.shared.sendPlace(current) }
    }

    /// You listened on the Watch later than here: go on from there.
    func adopt(_ update: HeardUpdate) {
        guard !(isPlaying && current?.id == update.id), shelf.adopt(update) else { return }
        write()
        if current?.id == update.id {
            current = shelf.book(id: update.id)
            player?.replaceCurrentItem(with: nil) // loads again at the new place
            updateNowPlaying()
        }
    }

    func skip(_ seconds: Double) {
        guard current != nil else { return }
        rememberPlace()
        guard let b = current else { return }
        go(to: b.place(movedBy: seconds))
    }

    func go(to place: BookPlace) {
        guard var b = current, b.chapters.indices.contains(place.chapter) else { return }
        let sameChapter = b.place.chapter == place.chapter && player?.currentItem?.status == .readyToPlay
        b.place = place
        current = b
        save()
        if sameChapter {
            player?.seek(to: CMTime(seconds: place.seconds, preferredTimescale: 600), toleranceBefore: .zero, toleranceAfter: .zero)
            updateNowPlaying()
        } else {
            let wasPlaying = isPlaying
            load()
            if !wasPlaying { pause() }
        }
    }

    func setSpeed(_ speed: Double) {
        guard var b = current else { return }
        b.speed = speed
        current = b
        save()
        player?.defaultRate = Float(speed)
        if isPlaying { player?.rate = Float(speed) }
        updateNowPlaying()
    }

    func setSleep(minutes: Int) { sleepAt = minutes > 0 ? Date().addingTimeInterval(Double(minutes) * 60) : nil }

    // MARK: Shelf

    /// On the list without playing it, so a place from the Watch has somewhere to go.
    func keep(_ b: ShelvedBook) {
        guard shelf.book(id: b.id) == nil else { return }
        shelf.put(b)
        write()
    }

    /// Takes a book off the list, with its place. Only when asked.
    func remove(id: String) {
        if current?.id == id {
            pause()
            player?.replaceCurrentItem(with: nil)
            current = nil
            MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
        }
        if let b = shelf.book(id: id) { BookFiles.deleteCopies(of: b) }
        Downloads.shared.remove(id)
        shelf.remove(id: id)
        write()
    }

    /// Marks the place you are at.
    func addBookmark(note: String) {
        rememberPlace()
        guard var b = current else { return }
        b.add(Bookmark(place: b.place, note: note.trimmingCharacters(in: .whitespacesAndNewlines)))
        current = b
        save()
    }

    func removeBookmark(_ mark: String, from id: String) {
        guard var b = current?.id == id ? current : shelf.book(id: id) else { return }
        b.removeBookmark(id: mark)
        if current?.id == id { current = b }
        shelf.put(b)
        write()
    }

    private func save() {
        guard let current else { return }
        shelf.put(current)
        write()
    }

    private func write() {
        lastSaved = Date()
        do { try JSONEncoder().encode(shelf).write(to: url, options: .atomic) }
        catch { message = "Could not save your place: \(error.localizedDescription)" }
    }

    /// Reads the place from the player. While a chapter is still loading, the old one stands.
    private func rememberPlace() {
        guard var b = current, let player, player.currentItem?.status == .readyToPlay else { return }
        let t = player.currentTime().seconds
        guard t.isFinite, t >= 0, !isLoading else { return }
        b.place.seconds = t
        b.heardAt = Date()
        current = b
        save()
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
            message = "This cannot be played now. Check your connection."
            return pause()
        }
        if let sleepAt, Date() >= sleepAt { return pause() }
        // Spoken tips stay clear: the book goes quiet while one is read.
        player.volume = Speaker.shared.isSpeaking ? 0.15 : 1
        let now = player.currentTime().seconds
        let length = item.duration.seconds
        if player.timeControlStatus == .playing, isLoading {
            // Loaded only once it plays at your place: until then the saved place stands.
            if now < b.place.seconds - 2, !(length.isFinite && b.place.seconds >= length) {
                player.seek(to: CMTime(seconds: b.place.seconds, preferredTimescale: 600))
            } else {
                isLoading = false
                updateNowPlaying()
            }
        }
        if length.isFinite, length > 0, now >= length - 0.5, player.timeControlStatus != .playing {
            return nextChapter()
        }
        if player.timeControlStatus == .paused, !isLoading { return pause() } // a call, or headphones taken out
        if !isLoading, now.isFinite {
            b.place.seconds = now
            current = b
            if Date().timeIntervalSince(lastSaved) > 5 { rememberPlace() }
        }
    }

    private func nextChapter() {
        guard var b = current else { return }
        if b.place.chapter + 1 < b.chapters.count {
            b.place = BookPlace(chapter: b.place.chapter + 1)
            current = b
            save()
            load()
        } else {
            pause()
            b.finish(at: Date())
            current = b
            save()
            message = "The end."
        }
    }

    // MARK: Lock screen and headphones

    private func updateNowPlaying() {
        guard let b = current, b.chapters.indices.contains(b.place.chapter) else { return }
        let chapter = b.chapters[b.place.chapter]
        var info: [String: Any] = [
            MPMediaItemPropertyTitle: chapter.title,
            MPMediaItemPropertyAlbumTitle: b.book.title,
            MPMediaItemPropertyArtist: b.book.author,
            MPNowPlayingInfoPropertyElapsedPlaybackTime: b.place.seconds,
            MPNowPlayingInfoPropertyPlaybackRate: isPlaying && !isLoading ? b.speed : 0
        ]
        if chapter.seconds > 0 { info[MPMediaItemPropertyPlaybackDuration] = Double(chapter.seconds) }
        MPNowPlayingInfoCenter.default().nowPlayingInfo = info
    }
}
