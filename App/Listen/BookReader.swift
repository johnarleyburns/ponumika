import AVFoundation
import MediaPlayer
import Observation
import PonumikaCore

/// Read with AI: reads a public-domain book aloud with a voice on this device, sentence by
/// sentence, and remembers the sentence. The text comes from Project Gutenberg once and is
/// kept here, so it also reads offline. Nothing is sent anywhere.
@MainActor @Observable
final class BookReader: NSObject, AVSpeechSynthesizerDelegate {
    static let shared = BookReader()
    static let speeds = [0.85, 1, 1.2, 1.5]

    /// Books you started, newest first.
    private(set) var places: [ReadingPlace] = []
    private(set) var book: ReadingBook?
    private(set) var text: ReadingText?
    private(set) var sentence = 0
    private(set) var isReading = false
    private(set) var message: String?
    /// It was the last thing you listened to, not a recorded audiobook.
    private(set) var isActive = false

    @ObservationIgnored private let synth = AVSpeechSynthesizer()
    @ObservationIgnored private var queued: [ObjectIdentifier: (utterance: AVSpeechUtterance, sentence: Int)] = [:]
    @ObservationIgnored private var raw: Data?
    @ObservationIgnored private var ticker: Task<Void, Never>?
    @ObservationIgnored private var isHeld = false
    @ObservationIgnored private let folder: URL
    private var listURL: URL { folder.appendingPathComponent("places.json") }

    private override init() {
        let dir = (try? FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                                appropriateFor: nil, create: true)) ?? FileManager.default.temporaryDirectory
        folder = dir.appendingPathComponent("reading", isDirectory: true)
        super.init()
        synth.delegate = self
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        if let data = try? Data(contentsOf: listURL) {
            if let loaded = try? JSONDecoder().decode([ReadingPlace].self, from: data) {
                places = loaded
            } else {
                // Kept under another name, never overwritten.
                try? FileManager.default.moveItem(at: listURL, to: folder.appendingPathComponent("places.unreadable-\(Int(Date().timeIntervalSince1970)).json"))
            }
        }
        watchInterruptions()
    }

    func place(_ id: Int) -> ReadingPlace? { places.first { $0.id == id } }

    // MARK: Opening

    private func file(_ id: Int) -> URL { folder.appendingPathComponent("\(id).txt") }

    /// Gets the text, from here when it was read before.
    func open(_ new: ReadingBook) async {
        if book == new, text != nil { return }
        pause()
        book = new
        text = nil
        raw = nil
        message = nil
        sentence = place(new.id)?.sentence ?? 0
        var data = try? Data(contentsOf: file(new.id))
        if data == nil {
            var request = URLRequest(url: Gutenberg.textURL(new.id))
            request.setValue("Ponumika (https://parso.guru)", forHTTPHeaderField: "User-Agent")
            if let (got, answer) = try? await URLSession.shared.data(for: request), (answer as? HTTPURLResponse)?.statusCode == 200 { data = got }
        }
        guard book == new else { return }
        guard let data else { message = "The book cannot be loaded. Check your connection."; return }
        let parsed = await Self.parse(data)
        guard book == new else { return }
        guard let parsed else { message = "This book has no public-domain text that can be read aloud."; return }
        raw = data
        text = parsed
        if sentence >= parsed.count { sentence = 0 }
    }

    @concurrent private static func parse(_ data: Data) async -> ReadingText? {
        ReadingText(gutenberg: String(decoding: data, as: UTF8.self))
    }

    // MARK: Reading

    func toggle() { isReading ? pause() : play() }

    func play(from place: Int? = nil) {
        guard let book, let text else { return }
        if let place { sentence = max(0, min(text.count - 1, place)) }
        NowListening.quiet(except: .reader)
        if let raw, !FileManager.default.fileExists(atPath: file(book.id).path) { try? raw.write(to: file(book.id), options: .atomic) }
        message = nil
        isReading = true
        isActive = true
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio)
        try? AVAudioSession.sharedInstance().setActive(true)
        SoundPlayer.shared.leavesSessionAlone = true
        RemoteControls.shared.use(.reader)
        begin()
        startTicker()
    }

    /// Goes on with the last book, for an activity.
    func resumeLatest() {
        guard let last = places.first(where: { $0.finishedAt == nil }) else { return }
        Task {
            await open(last.book)
            if book == last.book { play() }
        }
    }

    func pause() {
        silence()
        guard isReading else { return }
        isReading = false
        ticker?.cancel()
        ticker = nil
        SoundPlayer.shared.leavesSessionAlone = false
        save()
        updateNowPlaying()
    }

    /// A recorded book or music takes over.
    func giveWay() {
        pause()
        isActive = false
    }

    func go(to place: Int) {
        guard let text else { return }
        sentence = max(0, min(text.count - 1, place))
        save()
        if isReading { begin() }
    }

    var speed: Double {
        let v = UserDefaults.standard.double(forKey: "read.speed")
        return v == 0 ? 1 : v
    }

    func setSpeed(_ v: Double) {
        UserDefaults.standard.set(v, forKey: "read.speed")
        if isReading { begin() }
    }

    // MARK: Voice

    private var language: String { text?.language ?? String(AVSpeechSynthesisVoice.currentLanguageCode().prefix(2)) }

    /// The voices on this device for the book's language, best first.
    var voices: [AVSpeechSynthesisVoice] {
        AVSpeechSynthesisVoice.speechVoices().filter { $0.language.hasPrefix(language) }
            .sorted { $0.quality.rawValue != $1.quality.rawValue ? $0.quality.rawValue > $1.quality.rawValue : $0.name < $1.name }
    }

    /// The one you chose, else the best in your own region.
    var voice: AVSpeechSynthesisVoice? {
        if let id = UserDefaults.standard.string(forKey: "read.voice.\(language)"), let v = AVSpeechSynthesisVoice(identifier: id) { return v }
        let usual = AVSpeechSynthesisVoice.currentLanguageCode()
        let all = voices
        if let best = all.first, best.quality != .default { return all.first { $0.quality == best.quality && $0.language == usual } ?? best }
        return AVSpeechSynthesisVoice(language: usual.hasPrefix(language) ? usual : language) ?? all.first
    }

    func setVoice(_ id: String) {
        UserDefaults.standard.set(id, forKey: "read.voice.\(language)")
        if isReading { begin() }
    }

    // MARK: Sentences

    private func silence() {
        queued = [:]
        isHeld = false
        if synth.isSpeaking || synth.isPaused { synth.stopSpeaking(at: .immediate) }
    }

    /// Starts at the current sentence, with the next one ready so there is no gap.
    private func begin() {
        silence()
        let v = voice
        if v == nil { message = "This iPhone has no voice for this language. Add one in Settings, Accessibility, Spoken Content." }
        say(sentence)
        say(sentence + 1)
    }

    private func say(_ i: Int) {
        guard let words = text?.sentence(i), !queued.values.contains(where: { $0.sentence == i }) else { return }
        let u = AVSpeechUtterance(string: words)
        let s = speed
        // Above 1 the system's scale climbs faster than the speed does.
        u.rate = AVSpeechUtteranceDefaultSpeechRate * Float(s <= 1 ? s : 1 + (s - 1) / 3)
        u.voice = voice
        queued[ObjectIdentifier(u)] = (u, i)
        synth.speak(u)
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didStart utterance: AVSpeechUtterance) {
        let id = ObjectIdentifier(utterance)
        Task { @MainActor in self.started(id) }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        let id = ObjectIdentifier(utterance)
        Task { @MainActor in self.finished(id) }
    }

    private func started(_ id: ObjectIdentifier) {
        guard isReading, let now = queued[id] else { return } // one that was stopped
        sentence = now.sentence
        say(sentence + 1)
        save()
        updateNowPlaying()
    }

    private func finished(_ id: ObjectIdentifier) {
        guard isReading, let done = queued.removeValue(forKey: id), let text, done.sentence == text.count - 1 else { return }
        pause()
        sentence = 0
        save(finished: true)
        message = "The end."
    }

    /// Spoken tips stay clear: the book waits while one is read.
    private func startTicker() {
        ticker?.cancel()
        ticker = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(400))
                guard let self, !Task.isCancelled else { return }
                if Speaker.shared.isSpeaking, !self.isHeld {
                    self.isHeld = self.synth.pauseSpeaking(at: .word)
                } else if !Speaker.shared.isSpeaking, self.isHeld {
                    self.isHeld = false
                    self.synth.continueSpeaking()
                }
            }
        }
    }

    /// A phone call, or headphones taken out.
    private func watchInterruptions() {
        Task { [weak self] in
            for await began in NotificationCenter.default.notifications(named: AVAudioSession.interruptionNotification)
                .map({ $0.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt == AVAudioSession.InterruptionType.began.rawValue }) where began {
                self?.pause()
            }
        }
        Task { [weak self] in
            for await gone in NotificationCenter.default.notifications(named: AVAudioSession.routeChangeNotification)
                .map({ $0.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt == AVAudioSession.RouteChangeReason.oldDeviceUnavailable.rawValue }) where gone {
                self?.pause()
            }
        }
    }

    // MARK: Your place

    private func save(finished: Bool = false) {
        guard let book, let text else { return }
        var p = place(book.id) ?? ReadingPlace(book: book, of: text.count, readAt: Date())
        p.sentence = sentence
        p.of = text.count
        p.readAt = Date()
        p.finishedAt = finished ? Date() : nil
        places.removeAll { $0.id == book.id }
        places.insert(p, at: 0)
        write()
    }

    private func write() {
        do { try JSONEncoder().encode(places).write(to: listURL, options: .atomic) }
        catch { message = "Could not save your place: \(error.localizedDescription)" }
    }

    /// Takes a book off the list, with its place and its text. Only when asked.
    func remove(_ id: Int) {
        if book?.id == id { giveWay(); sentence = 0 }
        places.removeAll { $0.id == id }
        write()
        try? FileManager.default.removeItem(at: file(id))
    }

    private func updateNowPlaying() {
        guard isActive, let book else { return }
        MPNowPlayingInfoCenter.default().nowPlayingInfo = [
            MPMediaItemPropertyTitle: book.title,
            MPMediaItemPropertyArtist: book.author,
            MPNowPlayingInfoPropertyPlaybackRate: isReading ? speed : 0
        ]
    }
}

/// One thing plays at a time.
@MainActor
enum NowListening {
    case book, music, apple, reader, radio

    static func quiet(except kept: NowListening) {
        if kept != .book, BookPlayer.shared.isPlaying { BookPlayer.shared.pause() }
        if kept != .music { MusicPlayer.shared.stop() }
        if kept != .apple { AppleMusic.shared.stop() }
        if kept != .radio { RadioPlayer.shared.stop() }
        if kept != .reader { BookReader.shared.giveWay() }
    }

    /// An activity starts: goes on with the last book or episode. "Audiobook" means the
    /// book you heard last, recorded or read aloud here.
    static func resume(_ kind: Audiobook.Kind) {
        if kind == .book, let read = BookReader.shared.places.first(where: { $0.finishedAt == nil }),
           read.readAt > (BookPlayer.shared.shelf.latest(.book)?.heardAt ?? .distantPast) {
            BookReader.shared.resumeLatest()
        } else {
            BookPlayer.shared.resumeLatest(kind)
        }
    }

    static func pauseSpoken() {
        BookPlayer.shared.pause()
        BookReader.shared.pause()
    }
}
