import AVFoundation
import Observation
import PonumikaCore
import SwiftUI
import UniformTypeIdentifiers

/// Your songs, on this device only. Files you add are copied, so your originals are never touched.
@MainActor @Observable
final class MusicShelf {
    static let shared = MusicShelf()
    private(set) var library = MusicLibrary()
    private(set) var notice: String?
    private(set) var isAdding = false
    @ObservationIgnored private let url: URL
    @ObservationIgnored private let folder: URL

    private init() {
        let dir = (try? FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                                appropriateFor: nil, create: true)) ?? FileManager.default.temporaryDirectory
        url = dir.appendingPathComponent("music.json")
        folder = dir.appendingPathComponent("music", isDirectory: true)
        guard let data = try? Data(contentsOf: url) else { return }
        if let loaded = try? JSONDecoder().decode(MusicLibrary.self, from: data) {
            library = loaded
        } else {
            let backup = dir.appendingPathComponent("music.unreadable-\(Int(Date().timeIntervalSince1970)).json")
            try? FileManager.default.moveItem(at: url, to: backup)
            notice = "Your music list could not be read. It was kept as \(backup.lastPathComponent)."
        }
    }

    func fileURL(_ name: String) -> URL { folder.appendingPathComponent(name) }

    func add(_ songs: [Song]) {
        library.add(songs)
        save()
    }

    func toggleFavorite(_ id: String) {
        library.toggleFavorite(id: id)
        save()
    }

    /// Takes a song out, with the app's own copy. The original file is not touched.
    func remove(_ song: Song) {
        library.remove(id: song.id)
        guard save() else { return }
        if case .file(let name) = song.source { try? FileManager.default.removeItem(at: fileURL(name)) }
    }

    func addFiles(_ files: [URL]) async {
        isAdding = true
        notice = nil
        var failed: [String] = []
        for file in files {
            if let song = await copyIn(file) { add([song]) } else { failed.append(file.lastPathComponent) }
        }
        isAdding = false
        if !failed.isEmpty { notice = "Could not add \(failed.joined(separator: ", "))." }
    }

    private func copyIn(_ file: URL) async -> Song? {
        let id = UUID().uuidString
        let name = file.pathExtension.isEmpty ? id : "\(id).\(file.pathExtension)"
        let copy = fileURL(name)
        let folder = folder
        // Big files: not on the main thread.
        return await Task.detached(priority: .userInitiated) { () -> Song? in
            let scoped = file.startAccessingSecurityScopedResource()
            defer { if scoped { file.stopAccessingSecurityScopedResource() } }
            do {
                try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
                try FileManager.default.copyItem(at: file, to: copy)
                let asset = AVURLAsset(url: copy)
                guard try await asset.load(.isPlayable) else { throw CocoaError(.fileReadUnsupportedScheme) }
                var title = "", artist = ""
                for item in try await asset.load(.commonMetadata) {
                    if item.commonKey == .commonKeyTitle { title = try await item.load(.stringValue) ?? "" }
                    if item.commonKey == .commonKeyArtist { artist = try await item.load(.stringValue) ?? "" }
                }
                let length = try await asset.load(.duration).seconds
                return Song(id: id, title: title.isEmpty ? file.deletingPathExtension().lastPathComponent : title, artist: artist,
                            source: .file(name: name), seconds: length.isFinite ? Int(length) : 0)
            } catch {
                try? FileManager.default.removeItem(at: copy)
                return nil
            }
        }.value
    }

    @discardableResult
    private func save() -> Bool {
        do {
            try JSONEncoder().encode(library).write(to: url, options: .atomic)
            return true
        } catch {
            notice = "Could not save your music: \(error.localizedDescription)"
            return false
        }
    }
}

/// Library, Music: play, star, remove, and add from files or the free collections.
struct MusicLibraryView: View {
    @State private var shelf = MusicShelf.shared
    @State private var player = MusicPlayer.shared
    @State private var text = ""
    @State private var favoritesOnly = false
    @State private var choosing = false
    @State private var removing: Song?

    var body: some View {
        withTokens { tk in
            let songs = shelf.library.list(favoritesOnly: favoritesOnly, matching: text)
            List {
                if player.track != nil || player.message != nil {
                    Section("Playing") { MiniMusicPlayer(tokens: tk, plain: true) }
                }
                Section {
                    Button { choosing = true } label: { Label("Add files from this device", systemImage: "folder") }
                        .disabled(shelf.isAdding)
                    NavigationLink { AppleMusicView() } label: { Label("Apple Music", systemImage: "music.note.list") }
                    NavigationLink { FreeMusicView() } label: { Label("Find free music", systemImage: "magnifyingglass") }
                    if shelf.isAdding { HStack(spacing: Space.s2) { ProgressView(); Text("Adding").foregroundStyle(.secondary) } }
                    if let notice = shelf.notice { CautionLine(text: notice, tokens: tk) }
                }
                if shelf.library.songs.isEmpty {
                    Section { Text("No songs yet. What you add can play during activities: choose My music as the style.").foregroundStyle(.secondary) }
                } else {
                    Section {
                        Picker("Show", selection: $favoritesOnly) {
                            Text("All").tag(false)
                            Text("Favorites").tag(true)
                        }
                        .pickerStyle(.segmented)
                        if songs.isEmpty {
                            Text(text.isEmpty ? "No favorites yet. Tap a star." : "No song matches.").foregroundStyle(.secondary)
                        } else {
                            Button { player.play(songs.shuffled(), at: 0) } label: { Label("Shuffle", systemImage: "shuffle") }
                            WatchAudioButton(id: WatchAudio.musicID) {
                                WatchAudioLink.shared.sendMusic(songs, title: favoritesOnly ? "Favorites" : "My music")
                            }
                        }
                        ForEach(Array(songs.enumerated()), id: \.element.id) { i, song in row(song, at: i, in: songs, tk) }
                    } footer: {
                        Text("Files are copied into Ponumika and stay on this device. With favorites, My music plays only those.")
                    }
                }
            }
            .font(tk.body)
            .navigationTitle("Music")
            .searchable(text: $text, prompt: "Your songs")
            .fileImporter(isPresented: $choosing, allowedContentTypes: [.audio], allowsMultipleSelection: true) { result in
                if case .success(let files) = result { Task { await shelf.addFiles(files) } }
            }
            .confirmationDialog("Remove \(removing?.title ?? "this song")?", isPresented: Binding(get: { removing != nil }, set: { if !$0 { removing = nil } }),
                                titleVisibility: .visible, presenting: removing) { song in
                Button("Remove", role: .destructive) { shelf.remove(song) }
            } message: { song in
                if case .file = song.source { Text("Ponumika's copy is deleted. Your own file stays where it is.") }
            }
        }
    }

    private func row(_ song: Song, at i: Int, in songs: [Song], _ tk: Tokens) -> some View {
        HStack(spacing: Space.s2) {
            Button { player.play(songs, at: i) } label: {
                HStack {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(song.title).lineLimit(1).foregroundStyle(player.track?.id == song.id ? AnyShapeStyle(tk.accent) : AnyShapeStyle(.primary))
                        Text(song.credit).font(tk.caption).foregroundStyle(.secondary).lineLimit(1)
                    }
                    Spacer(minLength: 0)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Play \(song.title), \(song.credit)")
            Button { shelf.toggleFavorite(song.id) } label: {
                Image(systemName: song.isFavorite ? "star.fill" : "star").foregroundStyle(tk.accent)
                    .frame(minWidth: tk.tapTarget, minHeight: tk.tapTarget).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(song.isFavorite ? "Remove from favorites" : "Add to favorites")
        }
        .swipeActions {
            Button("Remove") { removing = song }.tint(.red)
        }
        .contextMenu {
            if let page = song.pageURL { Link("Open on archive.org", destination: page) }
            Button("Remove", role: .destructive) { removing = song }
        }
    }
}

/// Free music on archive.org: search, listen, add one song or all of an album.
struct FreeMusicView: View {
    @State private var text: String
    @State private var found: [IATrack] = []
    @State private var state = Loading.busy

    private enum Loading { case busy, done, failed }

    init(text: String = "") { _text = State(initialValue: text) }

    var body: some View {
        withTokens { tk in
            List {
                Section {
                    switch state {
                    case .busy:
                        HStack(spacing: Space.s2) { ProgressView(); Text("Looking").foregroundStyle(.secondary) }
                    case .failed:
                        Text("archive.org cannot be reached. Check your connection.").foregroundStyle(.secondary)
                        Button("Try again") { Task { await load() } }
                    case .done:
                        if found.isEmpty { Text("No free music matches.").foregroundStyle(.secondary) }
                        ForEach(found) { item in
                            NavigationLink { FreeAlbumView(item: item) } label: {
                                VStack(alignment: .leading, spacing: 0) {
                                    Text(item.title).lineLimit(2)
                                    Text(Song(item).credit).font(tk.caption).foregroundStyle(.secondary).lineLimit(1)
                                }
                            }
                        }
                    }
                } footer: {
                    Text("Only public domain, CC0 and CC BY. The credit shows while a song plays.")
                }
            }
            .font(tk.body)
            .navigationTitle("Free music")
            .searchable(text: $text, prompt: "Title, artist or kind of music")
            .autocorrectionDisabled()
            .task(id: text) {
                if !text.isEmpty { try? await Task.sleep(for: .milliseconds(500)) }
                if !Task.isCancelled { await load() }
            }
        }
    }

    private func load() async {
        state = .busy
        do {
            let (data, _) = try await URLSession.shared.data(from: ArchiveMusic.searchURL(text: text))
            guard !Task.isCancelled else { return }
            found = try ArchiveMusic.tracks(fromSearch: data)
            state = .done
        } catch {
            if !Task.isCancelled { state = .failed }
        }
    }
}

private struct FreeAlbumView: View {
    let item: IATrack
    @State private var songs: [Song] = []
    @State private var failed = false
    @State private var shelf = MusicShelf.shared
    @State private var player = MusicPlayer.shared

    var body: some View {
        withTokens { tk in
            List {
                Section {
                    Text(item.title).font(tk.title)
                    Text(Song(item).credit).foregroundStyle(.secondary)
                    Link("Open on archive.org", destination: item.pageURL)
                    if !songs.isEmpty {
                        let new = songs.filter { !shelf.library.contains($0.id) }
                        Button(new.isEmpty ? "All in your music" : "Add \(new.count == 1 ? "1 song" : "\(new.count) songs")") { shelf.add(new) }
                            .disabled(new.isEmpty)
                    }
                }
                if player.track != nil { Section("Playing") { MiniMusicPlayer(tokens: tk, plain: true) } }
                Section("Songs") {
                    if songs.isEmpty {
                        if failed {
                            Text("Nothing here can be played.").foregroundStyle(.secondary)
                        } else {
                            HStack(spacing: Space.s2) { ProgressView(); Text("Loading songs").foregroundStyle(.secondary) }
                        }
                    }
                    ForEach(Array(songs.enumerated()), id: \.element.id) { i, song in row(song, at: i, tk) }
                }
            }
            .font(tk.body)
            .navigationTitle("Free music")
            .navigationBarTitleDisplayMode(.inline)
            .task {
                guard songs.isEmpty else { return }
                if let (data, _) = try? await URLSession.shared.data(from: ArchiveMusic.metadataURL(id: item.id)) {
                    songs = ArchiveMusic.songs(fromMetadata: data, of: item)
                }
                failed = songs.isEmpty
            }
        }
    }

    private func row(_ song: Song, at i: Int, _ tk: Tokens) -> some View {
        let added = shelf.library.contains(song.id)
        return HStack(spacing: Space.s2) {
            Button { player.play(songs, at: i) } label: {
                HStack {
                    Text(song.title).lineLimit(2)
                    Spacer(minLength: 0)
                    if song.seconds > 0 { Text(ClockText.text(seconds: song.seconds)).monospacedDigit().foregroundStyle(.secondary) }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Play \(song.title)")
            Button { shelf.add([song]) } label: {
                Image(systemName: added ? "checkmark" : "plus").foregroundStyle(tk.accent)
                    .frame(minWidth: tk.tapTarget, minHeight: tk.tapTarget).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(added)
            .accessibilityLabel(added ? "In your music" : "Add \(song.title)")
        }
    }
}

/// The mood of the music during an activity, or your own library.
struct MusicStylePicker: View {
    @AppStorage("music.style") private var style = "auto"

    var body: some View {
        Picker("Music style", selection: $style) {
            Text("Automatic").tag("auto")
            Text("My music").tag("mine")
            Text("Apple Music").tag("apple")
            Text("Radio").tag("radio")
            ForEach(MusicStyle.allCases, id: \.rawValue) { Text($0.title).tag($0.rawValue) }
        }
    }
}

/// The song, its credit, play or pause, and next.
struct MiniMusicPlayer: View {
    let tokens: Tokens
    /// Inside a list row, which has its own background.
    var plain = false
    @State private var player = MusicPlayer.shared

    var body: some View {
        HStack(spacing: Space.s2) {
            if let track = player.track {
                VStack(alignment: .leading, spacing: 0) {
                    Text(track.title).font(tokens.body).lineLimit(1)
                    if let page = track.pageURL {
                        Link(destination: page) {
                            Text(track.credit).font(tokens.caption).foregroundStyle(tokens.accent).underline().lineLimit(1)
                        }
                    } else {
                        Text(track.credit).font(tokens.caption).foregroundStyle(.secondary).lineLimit(1)
                    }
                }
                Spacer(minLength: 0)
                button(player.isPlaying ? "pause.fill" : "play.fill", player.isPlaying ? "Pause music" : "Play music") { player.toggle() }
                button("forward.fill", "Next track") { Task { await player.next() } }
            } else if let message = player.message {
                CautionLine(text: message, tokens: tokens)
            } else {
                Text("Finding music…").font(tokens.caption).foregroundStyle(.secondary)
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
