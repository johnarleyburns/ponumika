import PonumikaCore
import SwiftUI

/// Library, Audiobooks: your books first, then search or the most heard at LibriVox.
struct AudiobooksView: View {
    @State private var player = BookPlayer.shared
    @State private var text = ""
    @State private var found: [Audiobook] = []
    @State private var state = Loading.busy
    @State private var choosing = false
    @State private var isAdding = false
    @State private var notice: String?

    private enum Loading { case busy, done, failed }

    var body: some View {
        withTokens { tk in
            List {
                let mine = player.shelf.newestFirst.filter { $0.book.kind == .book }
                if !mine.isEmpty, text.isEmpty {
                    Section("Your books") {
                        ForEach(mine) { b in
                            NavigationLink { BookView(book: b.book) } label: {
                                BookRow(book: b.book, detail: BookText.place(b), tokens: tk)
                            }
                        }
                    }
                }
                if text.isEmpty {
                    Section {
                        Button { choosing = true } label: { Label("Add your own book", systemImage: "folder") }
                            .disabled(isAdding)
                        if isAdding { HStack(spacing: Space.s2) { ProgressView(); Text("Copying").foregroundStyle(.secondary) } }
                        if let notice { CautionLine(text: notice, tokens: tk) }
                    } footer: {
                        Text("Choose one file, or all the files of one book together. Books with copy protection cannot be played.")
                    }
                }
                Section {
                    switch state {
                    case .busy:
                        HStack(spacing: Space.s2) { ProgressView(); Text("Looking").foregroundStyle(.secondary) }
                    case .failed:
                        Text("LibriVox cannot be reached. Check your connection.").foregroundStyle(.secondary)
                        Button("Try again") { Task { await load(text) } }
                    case .done:
                        if found.isEmpty { Text("No book matches.").foregroundStyle(.secondary) }
                        ForEach(found) { b in
                            NavigationLink { BookView(book: b) } label: { BookRow(book: b, detail: b.author, tokens: tk) }
                        }
                    }
                } header: {
                    Text(text.isEmpty ? "Most heard at LibriVox" : "Results")
                } footer: {
                    Text("Read by LibriVox volunteers, public domain, streamed from archive.org.")
                }
            }
            .font(tk.body)
            .navigationTitle("Audiobooks")
            .searchable(text: $text, prompt: "Title or author")
            .autocorrectionDisabled()
            .fileImporter(isPresented: $choosing, allowedContentTypes: [.audio], allowsMultipleSelection: true) { result in
                guard case .success(let files) = result, !files.isEmpty else { return }
                isAdding = true
                notice = nil
                Task {
                    if let b = await BookFiles.importBook(files) { player.keep(b) }
                    else { notice = "These files could not be added. One of them cannot be played." }
                    isAdding = false
                }
            }
            .task(id: text) {
                // Waits until you stop typing.
                if !text.isEmpty { try? await Task.sleep(for: .milliseconds(500)) }
                if !Task.isCancelled { await load(text) }
            }
        }
    }

    private func load(_ query: String) async {
        state = .busy
        do {
            let (data, _) = try await URLSession.shared.data(from: LibriVox.searchURL(query))
            guard !Task.isCancelled else { return }
            found = try LibriVox.books(fromSearch: data)
            state = .done
        } catch {
            if !Task.isCancelled { state = .failed }
        }
    }
}

enum BookText {
    static func place(_ b: ShelvedBook) -> String {
        if b.finishedAt != nil { return "Heard" }
        if b.chapters.count == 1 {
            let at = ClockText.text(seconds: Int(b.place.seconds))
            return b.secondsLeft.map { "\(at) · \(DurationText.short(seconds: $0)) left" } ?? at
        }
        let chapter = "Part \(b.place.chapter + 1) of \(b.chapters.count), \(ClockText.text(seconds: Int(b.place.seconds)))"
        return b.secondsLeft.map { "\(chapter) · \(DurationText.short(seconds: $0)) left" } ?? chapter
    }
}

struct BookRow: View {
    let book: Audiobook
    let detail: String
    let tokens: Tokens

    var body: some View {
        HStack(spacing: Space.s3) {
            BookCover(book: book, size: tokens.tapTarget, tokens: tokens)
            VStack(alignment: .leading, spacing: 0) {
                Text(book.title).font(tokens.body).lineLimit(2)
                if !detail.isEmpty { Text(detail).font(tokens.caption).foregroundStyle(.secondary).lineLimit(1) }
            }
        }
        .accessibilityElement(children: .combine)
    }
}

struct BookCover: View {
    let book: Audiobook
    let size: CGFloat
    let tokens: Tokens

    var body: some View {
        AsyncImage(url: book.coverURL) { $0.resizable().scaledToFill() } placeholder: {
            Color.secondary.opacity(0.15).overlay { Image(systemName: "book").foregroundStyle(.secondary) }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: tokens.controlRadius / 2, style: .continuous))
        .accessibilityHidden(true)
    }
}

/// One book: play, skip, speed, sleep timer and its parts.
struct BookView: View {
    let book: Audiobook
    /// Known already for a podcast episode; a book's parts are fetched.
    var given: [BookChapter] = []
    @State private var player = BookPlayer.shared
    @State private var fetched: [BookChapter] = []
    @State private var failed = false
    @State private var removing = false
    @State private var marking = false
    @State private var note = ""
    @Environment(\.dismiss) private var dismiss

    private var mine: ShelvedBook? { player.current?.id == book.id ? player.current : player.shelf.book(id: book.id) }
    private var isCurrent: Bool { player.current?.id == book.id }
    private var chapters: [BookChapter] { mine?.chapters ?? (given.isEmpty ? fetched : given) }
    private var isBook: Bool { book.kind == .book }

    var body: some View {
        withTokens { tk in
            List {
                Section {
                    VStack(spacing: Space.s3) {
                        BookCover(book: book, size: 160 * tk.scale, tokens: tk)
                        Text(book.title).font(tk.title).multilineTextAlignment(.center)
                        Text(book.author).font(tk.body).foregroundStyle(.secondary).multilineTextAlignment(.center)
                        if let mine { Text(BookText.place(mine)).font(tk.caption).foregroundStyle(.secondary).monospacedDigit() }
                        controls(tk)
                        if let message = player.message { CautionLine(text: message, tokens: tk) }
                    }
                    .frame(maxWidth: .infinity)
                }
                if isCurrent {
                    Section {
                        Picker("Speed", selection: Binding(get: { mine?.speed ?? 1 }, set: { player.setSpeed($0) })) {
                            ForEach([0.75, 1, 1.25, 1.5, 2], id: \.self) { Text("\($0.formatted())×").tag($0) }
                        }
                        LabeledContent("Sleep timer") {
                            Menu(player.sleepAt.map { "Stops \($0.formatted(date: .omitted, time: .shortened))" } ?? "Off") {
                                Button("Off") { player.setSleep(minutes: 0) }
                                ForEach([15, 30, 45, 60], id: \.self) { m in Button("\(m) min") { player.setSleep(minutes: m) } }
                            }
                        }
                    }
                }
                if let mine { marks(mine, tk) }
                if isBook { parts(tk) }
                Section {
                    if let page = book.pageURL {
                        Link(isBook ? "LibriVox on archive.org, public domain" : "Episode page", destination: page)
                    }
                    if !chapters.isEmpty {
                        if !book.isOwn { DownloadButton(id: book.id, chapters: chapters) }
                        WatchAudioButton(id: book.id) {
                            let item = mine ?? ShelvedBook(book: book, chapters: chapters, heardAt: .distantPast)
                            player.keep(item)
                            WatchAudioLink.shared.send(item)
                        }
                    }
                    if mine != nil {
                        Button(isBook ? "Remove from your books" : "Forget this episode", role: .destructive) { removing = true }
                            .confirmationDialog("Remove \(book.title)? Your place and bookmarks in it are forgotten.\(book.isOwn ? " Ponumika's copy is deleted; your own file stays where it is." : "")", isPresented: $removing,
                                                titleVisibility: .visible) {
                                Button("Remove", role: .destructive) { player.remove(id: book.id); if book.isOwn { dismiss() } }
                            }
                    }
                }
            }
            .font(tk.body)
            .navigationTitle(isBook ? "Audiobook" : "Podcast")
            .navigationBarTitleDisplayMode(.inline)
            .task { await load() }
            .alert("Bookmark", isPresented: $marking) {
                TextField("Note, if you like", text: $note)
                Button("Save") { player.addBookmark(note: note); note = "" }
                Button("Cancel", role: .cancel) { note = "" }
            }
        }
    }

    @ViewBuilder private func marks(_ b: ShelvedBook, _ tk: Tokens) -> some View {
        let named = b.bookmarks.filter { $0.kind == .chapter }
        let own = b.bookmarks.filter { $0.kind == .mine }
        if isCurrent || !own.isEmpty {
            Section("Bookmarks") {
                if isCurrent { Button { marking = true } label: { Label("Bookmark here", systemImage: "bookmark") } }
                ForEach(own) { m in
                    mark(m, m.note.isEmpty ? "Bookmark" : m.note, b)
                        .swipeActions { Button("Delete", role: .destructive) { player.removeBookmark(m.id, from: b.id) } }
                }
            }
        }
        if !named.isEmpty { Section("Chapters") { ForEach(named) { mark($0, $0.note, b) } } }
    }

    private func mark(_ m: Bookmark, _ title: String, _ b: ShelvedBook) -> some View {
        Button { start(at: m.place) } label: {
            HStack {
                Text(title).lineLimit(2)
                Spacer()
                Text((b.chapters.count > 1 ? "Part \(m.place.chapter + 1), " : "") + ClockText.text(seconds: Int(m.place.seconds)))
                    .monospacedDigit().foregroundStyle(.secondary)
            }
        }
        .foregroundStyle(.primary)
    }

    private func controls(_ tk: Tokens) -> some View {
        HStack(spacing: Space.s5) {
            icon("gobackward.15", "Back 15 seconds", tk) { player.skip(-15) }.disabled(!isCurrent)
            Button(action: playOrPause) {
                Group {
                    if isCurrent, player.isLoading { ProgressView().tint(Color(.systemBackground)) }
                    else { Image(systemName: isCurrent && player.isPlaying ? "pause.fill" : "play.fill").font(tk.title) }
                }
                .foregroundStyle(Color(.systemBackground))
                .frame(width: tk.ctaHeight * 1.3, height: tk.ctaHeight * 1.3)
                .background(tk.accent, in: Circle())
            }
            .buttonStyle(.plain)
            .disabled(chapters.isEmpty)
            .accessibilityLabel(isCurrent && player.isPlaying ? "Pause" : mine == nil ? "Play" : "Resume")
            icon("goforward.15", "Forward 15 seconds", tk) { player.skip(15) }.disabled(!isCurrent)
        }
    }

    private func icon(_ symbol: String, _ label: String, _ tk: Tokens, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol).font(tk.title).frame(minWidth: tk.tapTarget, minHeight: tk.tapTarget).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .foregroundStyle(tk.accent)
        .accessibilityLabel(label)
    }

    private func parts(_ tk: Tokens) -> some View {
        Section("Parts") {
            if chapters.isEmpty {
                if failed {
                    Text("The parts cannot be loaded. Check your connection.").foregroundStyle(.secondary)
                    Button("Try again") { Task { await load() } }
                } else {
                    HStack(spacing: Space.s2) { ProgressView(); Text("Loading the parts").foregroundStyle(.secondary) }
                }
            }
            ForEach(Array(chapters.enumerated()), id: \.offset) { i, c in
                Button { start(at: BookPlace(chapter: i)) } label: {
                    HStack {
                        Text(c.title).lineLimit(2)
                        Spacer()
                        if mine?.place.chapter == i { Image(systemName: "speaker.wave.2").foregroundStyle(tk.accent).accessibilityLabel("You are here") }
                        if c.seconds > 0 { Text(ClockText.text(seconds: c.seconds)).monospacedDigit().foregroundStyle(.secondary) }
                    }
                }
                .foregroundStyle(.primary)
            }
        }
    }

    private func playOrPause() {
        if isCurrent { player.toggle() } else { start(at: nil) }
    }

    private func start(at place: BookPlace?) {
        var b = mine ?? ShelvedBook(book: book, chapters: chapters, heardAt: Date())
        // A new episode starts at the speed you last used for podcasts.
        if mine == nil, !isBook, let last = player.shelf.newestFirst.first(where: { $0.book.kind == .podcast }) { b.speed = last.speed }
        player.play(b, at: place)
    }

    private func load() async {
        guard isBook, !book.isOwn, chapters.isEmpty else { return }
        failed = false
        if let (data, _) = try? await URLSession.shared.data(from: ArchiveMusic.metadataURL(id: book.id)) {
            fetched = LibriVox.chapters(fromMetadata: data, id: book.id)
        }
        failed = fetched.isEmpty
    }
}

/// What plays during an activity. One choice, kept in the two settings older builds know.
enum RunAudio: String, CaseIterable {
    case none, music, book, podcast

    static var current: RunAudio {
        let d = UserDefaults.standard
        if d.bool(forKey: "run.podcast") { return .podcast }
        return d.bool(forKey: "run.book") ? .book : d.bool(forKey: "run.music") ? .music : .none
    }

    /// What the spoken-word player should go on with, or nil.
    var spoken: Audiobook.Kind? { self == .book ? .book : self == .podcast ? .podcast : nil }
}

struct RunAudioPicker: View {
    let title: String
    @AppStorage("run.music") private var music = false
    @AppStorage("run.book") private var book = false
    @AppStorage("run.podcast") private var podcast = false

    var body: some View {
        Picker(title, selection: Binding(get: { podcast ? RunAudio.podcast : book ? .book : music ? .music : .none },
                                         set: { music = $0 == .music; book = $0 == .book; podcast = $0 == .podcast })) {
            Text("Music").tag(RunAudio.music)
            Text("Audiobook").tag(RunAudio.book)
            Text("Podcast").tag(RunAudio.podcast)
            Text("Quiet").tag(RunAudio.none)
        }
    }
}

/// The book's controls on a run screen.
struct MiniBookPlayer: View {
    let tokens: Tokens
    @State private var player = BookPlayer.shared
    @State private var reader = BookReader.shared

    var body: some View {
        HStack(spacing: 0) {
            if reader.isActive, let b = reader.book {
                VStack(alignment: .leading, spacing: 0) {
                    Text(b.title).font(tokens.body).lineLimit(1)
                    Text(reader.message ?? reader.place(b.id)?.progress ?? "").font(tokens.caption).foregroundStyle(.secondary).lineLimit(1)
                }
                .accessibilityElement(children: .combine)
                Spacer(minLength: Space.s1)
                button("backward.fill", "Previous sentence") { reader.go(to: reader.sentence - 1) }
                button(reader.isReading ? "pause.fill" : "play.fill", reader.isReading ? "Pause" : "Read aloud") { reader.toggle() }
                button("forward.fill", "Next sentence") { reader.go(to: reader.sentence + 1) }
            } else if let b = player.current {
                VStack(alignment: .leading, spacing: 0) {
                    Text(b.book.title).font(tokens.body).lineLimit(1)
                    Text(player.message ?? BookText.place(b)).font(tokens.caption).foregroundStyle(.secondary).lineLimit(1).monospacedDigit()
                }
                .accessibilityElement(children: .combine)
                Spacer(minLength: Space.s1)
                button("gobackward.15", "Back 15 seconds") { player.skip(-15) }
                button(player.isPlaying ? "pause.fill" : "play.fill", player.isPlaying ? "Pause" : "Play") { player.toggle() }
                button("goforward.15", "Forward 15 seconds") { player.skip(15) }
            } else {
                Text(player.message ?? "Choose something to hear first: More, Library.")
                    .font(tokens.caption).foregroundStyle(.secondary)
            }
        }
        .padding(.leading, Space.s3)
        .frame(maxWidth: .infinity, minHeight: tokens.tapTarget, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground),
                    in: RoundedRectangle(cornerRadius: tokens.controlRadius, style: .continuous))
    }

    private func button(_ symbol: String, _ label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol).font(tokens.body).frame(minWidth: 40, minHeight: tokens.tapTarget).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .foregroundStyle(tokens.accent)
        .accessibilityLabel(label)
    }
}
