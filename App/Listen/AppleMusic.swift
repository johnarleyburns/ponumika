import Observation
// MusicKit's player classes are not marked Sendable, while their async methods are
// imported as concurrent. Every call here stays on the main actor (as in Platterhead).
@preconcurrency import MusicKit
import PonumikaCore
import SwiftUI

/// Apple Music through Apple's own player: your playlists and the catalogue. Apple keeps
/// the sound, the lock screen and the account; Ponumika only asks it to play. Needs your
/// permission, and a subscription for full songs.
@MainActor @Observable
final class AppleMusic {
    static let shared = AppleMusic()

    private(set) var access = MusicAuthorization.currentStatus
    /// Nil until it has been looked up.
    private(set) var hasSubscription: Bool?
    private(set) var title: String?
    private(set) var artist = ""
    private(set) var isPlaying = false
    private(set) var isLoading = false
    private(set) var message: String?
    /// What plays when an activity starts.
    private(set) var pick: AppleMusicPick?

    @ObservationIgnored private let player = ApplicationMusicPlayer.shared
    @ObservationIgnored private var ticker: Task<Void, Never>?
    /// Goes up with every new choice, so an older answer is dropped.
    @ObservationIgnored private var generation = 0

    private init() {
        if let data = UserDefaults.standard.data(forKey: "apple.pick") { pick = try? JSONDecoder().decode(AppleMusicPick.self, from: data) }
    }

    /// It has something loaded, playing or paused.
    var isActive: Bool { title != nil || isLoading }

    func connect() async {
        access = await MusicAuthorization.request()
        await checkSubscription()
    }

    /// Never asks; only looks.
    func refresh() async {
        access = MusicAuthorization.currentStatus
        await checkSubscription()
    }

    private func checkSubscription() async {
        guard access == .authorized else { return }
        hasSubscription = (try? await MusicSubscription.current)?.canPlayCatalogContent
    }

    func use(_ new: AppleMusicPick?) {
        pick = new
        UserDefaults.standard.set(new.flatMap { try? JSONEncoder().encode($0) }, forKey: "apple.pick")
    }

    func playForActivity() {
        guard access == .authorized else { return say("Connect Apple Music first: More, Library, Music.") }
        guard let pick else { return say("Choose what to play first: More, Library, Music, Apple Music.") }
        play(pick, shuffled: pick.kind == .playlist)
    }

    private func say(_ text: String) {
        stop()
        message = text
    }

    func play(_ pick: AppleMusicPick, shuffled: Bool = false) {
        generation += 1
        let mine = generation
        message = nil
        isLoading = true
        Task {
            do {
                guard try await fill(pick) else {
                    if mine == generation { say("This is no longer in Apple Music.") }
                    return
                }
                guard mine == generation else { return }
                if BookPlayer.shared.isPlaying { BookPlayer.shared.pause() }
                MusicPlayer.shared.stop()
                RemoteControls.shared.release()
                player.state.shuffleMode = shuffled ? .songs : .off
                // An activity can outlast an album.
                player.state.repeatMode = .all
                try await player.play()
                guard mine == generation else { return player.stop() }
                isLoading = false
                startTicker()
            } catch {
                guard mine == generation else { return }
                say(hasSubscription == false ? "Full songs need an Apple Music subscription."
                    : "Apple Music cannot play this now. Check your connection.")
            }
        }
    }

    /// Finds the music again by its id and hands it to the player.
    private func fill(_ pick: AppleMusicPick) async throws -> Bool {
        let id = MusicItemID(pick.id)
        switch (pick.kind, pick.isLibrary) {
        case (.playlist, true):
            var r = MusicLibraryRequest<MusicKit.Playlist>()
            r.filter(matching: \.id, equalTo: id)
            guard let found = try await r.response().items.first else { return false }
            player.queue = ApplicationMusicPlayer.Queue(for: [found])
        case (.playlist, false):
            let r = MusicCatalogResourceRequest<MusicKit.Playlist>(matching: \.id, equalTo: id)
            guard let found = try await r.response().items.first else { return false }
            player.queue = ApplicationMusicPlayer.Queue(for: [found])
        case (.album, _):
            let r = MusicCatalogResourceRequest<MusicKit.Album>(matching: \.id, equalTo: id)
            guard let found = try await r.response().items.first else { return false }
            player.queue = ApplicationMusicPlayer.Queue(for: [found])
        case (.song, _):
            let r = MusicCatalogResourceRequest<MusicKit.Song>(matching: \.id, equalTo: id)
            guard let found = try await r.response().items.first else { return false }
            player.queue = ApplicationMusicPlayer.Queue(for: [found])
        }
        return true
    }

    func toggle() {
        if isPlaying {
            player.pause()
            isPlaying = false
        } else {
            Task {
                do { try await player.play(); startTicker() } catch { message = "Apple Music cannot play this now." }
            }
        }
    }

    func next() {
        Task { try? await player.skipToNextEntry(); look() }
    }

    func stop() {
        generation += 1
        ticker?.cancel()
        ticker = nil
        if isActive { player.stop() }
        title = nil
        artist = ""
        isPlaying = false
        isLoading = false
        message = nil
    }

    /// MusicKit says what is playing only when asked.
    private func startTicker() {
        look()
        ticker?.cancel()
        ticker = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                guard let self, !Task.isCancelled else { return }
                self.look()
            }
        }
    }

    private func look() {
        let on = player.state.playbackStatus == .playing
        if on != isPlaying { isPlaying = on }
        guard let entry = player.queue.currentEntry else { return }
        if entry.title != title { title = entry.title }
        if (entry.subtitle ?? "") != artist { artist = entry.subtitle ?? "" }
    }

    // MARK: Finding

    struct Found: Identifiable {
        let pick: AppleMusicPick
        let detail: String
        let artwork: URL?
        var id: String { pick.kind.rawValue + pick.id }
    }

    func myPlaylists() async throws -> [Found] {
        var r = MusicLibraryRequest<MusicKit.Playlist>()
        r.limit = 200
        return try await r.response().items.map {
            Found(pick: AppleMusicPick(kind: .playlist, id: $0.id.rawValue, title: $0.name, isLibrary: true),
                  detail: $0.curatorName ?? "Playlist", artwork: nil)
        }
    }

    func search(_ text: String) async throws -> [Found] {
        var r = MusicCatalogSearchRequest(term: text, types: [MusicKit.Playlist.self, MusicKit.Album.self, MusicKit.Song.self])
        r.limit = 12
        let a = try await r.response()
        let playlists = a.playlists.map {
            Found(pick: AppleMusicPick(kind: .playlist, id: $0.id.rawValue, title: $0.name, isLibrary: false),
                  detail: "Playlist" + ($0.curatorName.map { " · " + $0 } ?? ""), artwork: $0.artwork?.url(width: 160, height: 160))
        }
        let albums = a.albums.map {
            Found(pick: AppleMusicPick(kind: .album, id: $0.id.rawValue, title: $0.title, isLibrary: false),
                  detail: "Album · " + $0.artistName, artwork: $0.artwork?.url(width: 160, height: 160))
        }
        let songs = a.songs.map {
            Found(pick: AppleMusicPick(kind: .song, id: $0.id.rawValue, title: $0.title, isLibrary: false),
                  detail: "Song · " + $0.artistName, artwork: $0.artwork?.url(width: 160, height: 160))
        }
        return playlists + albums + songs
    }
}

/// Library, Music, Apple Music: connect, play, and choose what plays during activities.
struct AppleMusicView: View {
    @State private var apple = AppleMusic.shared
    @State private var text = ""
    @State private var playlists: [AppleMusic.Found] = []
    @State private var found: [AppleMusic.Found] = []
    @State private var state = Loading.done
    @AppStorage("music.style") private var style = "auto"
    @AppStorage("run.music") private var music = false
    @AppStorage("run.book") private var book = false
    @AppStorage("run.podcast") private var podcast = false

    private enum Loading { case busy, done, failed }

    var body: some View {
        withTokens { tk in
            List {
                if apple.access == .authorized { connected(tk) } else { ask(tk) }
            }
            .font(tk.body)
            .navigationTitle("Apple Music")
            .searchable(text: $text, prompt: "Playlist, album or song")
            .autocorrectionDisabled()
            .task(id: "\(text) \(apple.access == .authorized)") { await load() }
        }
    }

    @ViewBuilder private func ask(_ tk: Tokens) -> some View {
        Section {
            if apple.access == .denied || apple.access == .restricted {
                Text("Ponumika may not use Apple Music. Allow it in Settings, Apps, Ponumika, Media and Apple Music.").foregroundStyle(.secondary)
            } else {
                Button("Connect Apple Music") { Task { await apple.connect() } }
            }
        } footer: {
            Text("Optional. Plays your playlists and the catalogue during activities. Full songs need an Apple Music subscription. Your iPhone asks for permission once.")
        }
    }

    @ViewBuilder private func connected(_ tk: Tokens) -> some View {
        if apple.hasSubscription == false {
            Section { CautionLine(text: "No Apple Music subscription found. Only music you bought can play.", tokens: tk) }
        }
        if apple.isActive || apple.message != nil {
            Section("Playing") { AppleMusicBar(tokens: tk, plain: true) }
        }
        if let pick = apple.pick {
            Section("During activities") {
                LabeledContent("Plays", value: pick.title)
                if !isChosen { Button("Use Apple Music in activities", action: choose) }
            }
        }
        Section(text.isEmpty ? "Your playlists" : "Results") {
            let list = text.isEmpty ? playlists : found
            switch state {
            case .busy: HStack(spacing: Space.s2) { ProgressView(); Text("Looking").foregroundStyle(.secondary) }
            case .failed:
                Text("Apple Music cannot be reached now.").foregroundStyle(.secondary)
                Button("Try again") { Task { await load() } }
            case .done:
                if list.isEmpty { Text(text.isEmpty ? "No playlists yet. Search for one." : "Nothing matches.").foregroundStyle(.secondary) }
                ForEach(list) { row($0, tk) }
            }
        }
    }

    private var isChosen: Bool { music && !book && !podcast && style == "apple" }

    private func choose() {
        style = "apple"
        music = true
        book = false
        podcast = false
    }

    private func row(_ f: AppleMusic.Found, _ tk: Tokens) -> some View {
        let used = apple.pick == f.pick
        return HStack(spacing: Space.s3) {
            Button { apple.play(f.pick) } label: {
                HStack(spacing: Space.s3) {
                    AsyncImage(url: f.artwork) { $0.resizable().scaledToFill() } placeholder: {
                        Color.secondary.opacity(0.15).overlay { Image(systemName: "music.note").foregroundStyle(.secondary) }
                    }
                    .frame(width: tk.tapTarget, height: tk.tapTarget)
                    .clipShape(RoundedRectangle(cornerRadius: tk.controlRadius / 2, style: .continuous))
                    .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 0) {
                        Text(f.pick.title).lineLimit(2)
                        Text(f.detail).font(tk.caption).foregroundStyle(.secondary).lineLimit(1)
                    }
                    Spacer(minLength: 0)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Play \(f.pick.title), \(f.detail)")
            Button {
                apple.use(used ? nil : f.pick)
                if !used { choose() }
            } label: {
                Image(systemName: used ? "checkmark.circle.fill" : "circle").foregroundStyle(tk.accent)
                    .frame(minWidth: tk.tapTarget, minHeight: tk.tapTarget).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(used ? "Used in activities" : "Use in activities")
        }
    }

    private func load() async {
        await apple.refresh()
        guard apple.access == .authorized else { return }
        let query = text.trimmingCharacters(in: .whitespaces)
        if query.isEmpty, !playlists.isEmpty { state = .done; return }
        state = .busy
        if !query.isEmpty { try? await Task.sleep(for: .milliseconds(500)) }
        guard !Task.isCancelled else { return }
        do {
            if query.isEmpty { playlists = try await apple.myPlaylists() } else { found = try await apple.search(query) }
            if !Task.isCancelled { state = .done }
        } catch {
            if !Task.isCancelled { state = .failed }
        }
    }
}

/// The song from Apple Music, with play or pause and next.
struct AppleMusicBar: View {
    let tokens: Tokens
    var plain = false
    @State private var apple = AppleMusic.shared

    var body: some View {
        HStack(spacing: Space.s2) {
            if let title = apple.title {
                VStack(alignment: .leading, spacing: 0) {
                    Text(title).font(tokens.body).lineLimit(1)
                    Text(apple.artist.isEmpty ? "Apple Music" : "\(apple.artist), Apple Music")
                        .font(tokens.caption).foregroundStyle(.secondary).lineLimit(1)
                }
                .accessibilityElement(children: .combine)
                Spacer(minLength: 0)
                button(apple.isPlaying ? "pause.fill" : "play.fill", apple.isPlaying ? "Pause music" : "Play music") { apple.toggle() }
                button("forward.fill", "Next song") { apple.next() }
            } else if let message = apple.message {
                CautionLine(text: message, tokens: tokens)
            } else {
                Text("Starting Apple Music…").font(tokens.caption).foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, plain ? 0 : Space.s3)
        .frame(maxWidth: .infinity, minHeight: tokens.tapTarget, alignment: .leading)
        .background(plain ? AnyShapeStyle(.clear) : AnyShapeStyle(Color(.secondarySystemGroupedBackground)),
                    in: RoundedRectangle(cornerRadius: tokens.controlRadius, style: .continuous))
    }

    private func button(_ symbol: String, _ label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol).frame(minWidth: tokens.tapTarget, minHeight: tokens.tapTarget).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}
