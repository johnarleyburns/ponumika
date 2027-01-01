import PonumikaCore
import SwiftUI

/// Library, Audiobooks: your books first, then search or the most heard at LibriVox.
struct AudiobooksView: View {
    @State private var player = BookPlayer.shared
    @State private var text = ""
    @State private var found: [Audiobook] = []
    @State private var state = Loading.busy

    private enum Loading { case busy, done, failed }

    var body: some View {
        withTokens { tk in
            List {
                let mine = player.shelf.newestFirst
                if !mine.isEmpty, text.isEmpty {
                    Section("Your books") {
                        ForEach(mine) { b in
                            NavigationLink { BookView(book: b.book) } label: {
                                BookRow(book: b.book, detail: BookText.place(b), tokens: tk)
                            }
                        }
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
        let chapter = "Part \(b.place.chapter + 1) of \(b.chapters.count), \(ClockText.text(seconds: Int(b.place.seconds)))"
        return b.secondsLeft.map { "\(chapter) · \(DurationText.short(seconds: $0)) left" } ?? chapter
    }
}

private struct BookRow: View {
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

private struct BookCover: View {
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
    @State private var player = BookPlayer.shared
    @State private var fetched: [BookChapter] = []
    @State private var failed = false
    @State private var removing = false

    private var mine: ShelvedBook? { player.current?.id == book.id ? player.current : player.shelf.book(id: book.id) }
    private var isCurrent: Bool { player.current?.id == book.id }
    private var chapters: [BookChapter] { mine?.chapters ?? fetched }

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
                parts(tk)
                Section {
                    Link("LibriVox on archive.org, public domain", destination: book.pageURL)
                    if mine != nil {
                        Button("Remove from your books", role: .destructive) { removing = true }
                            .confirmationDialog("Remove this book? Your place in it is forgotten.", isPresented: $removing,
                                                titleVisibility: .visible) {
                                Button("Remove", role: .destructive) { player.remove(id: book.id) }
                            }
                    }
                }
            }
            .font(tk.body)
            .navigationTitle("Audiobook")
            .navigationBarTitleDisplayMode(.inline)
            .task { await load() }
        }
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
        player.play(mine ?? ShelvedBook(book: book, chapters: chapters, heardAt: Date()), at: place)
    }

    private func load() async {
        guard chapters.isEmpty else { return }
        failed = false
        if let (data, _) = try? await URLSession.shared.data(from: ArchiveMusic.metadataURL(id: book.id)) {
            fetched = LibriVox.chapters(fromMetadata: data, id: book.id)
        }
        failed = fetched.isEmpty
    }
}

/// What plays during an activity. One choice, kept in the two settings older builds know.
enum RunAudio: String, CaseIterable {
    case none, music, book

    static var current: RunAudio {
        let d = UserDefaults.standard
        return d.bool(forKey: "run.book") ? .book : d.bool(forKey: "run.music") ? .music : .none
    }
}

struct RunAudioPicker: View {
    let title: String
    @AppStorage("run.music") private var music = false
    @AppStorage("run.book") private var book = false

    var body: some View {
        Picker(title, selection: Binding(get: { book ? RunAudio.book : music ? .music : .none },
                                         set: { music = $0 == .music; book = $0 == .book })) {
            Text("Music").tag(RunAudio.music)
            Text("Audiobook").tag(RunAudio.book)
            Text("Quiet").tag(RunAudio.none)
        }
    }
}

/// The book's controls on a run screen.
struct MiniBookPlayer: View {
    let tokens: Tokens
    @State private var player = BookPlayer.shared

    var body: some View {
        HStack(spacing: 0) {
            if let b = player.current {
                VStack(alignment: .leading, spacing: 0) {
                    Text(b.book.title).font(tokens.body).lineLimit(1)
                    Text(player.message ?? BookText.place(b)).font(tokens.caption).foregroundStyle(.secondary).lineLimit(1).monospacedDigit()
                }
                .accessibilityElement(children: .combine)
                Spacer(minLength: Space.s1)
                button("gobackward.15", "Back 15 seconds") { player.skip(-15) }
                button(player.isPlaying ? "pause.fill" : "play.fill", player.isPlaying ? "Pause the book" : "Play the book") { player.toggle() }
                button("goforward.15", "Forward 15 seconds") { player.skip(15) }
            } else {
                Text(player.message ?? "Choose a book first: More, Library, Audiobooks.")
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
