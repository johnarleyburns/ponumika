import Observation
import PonumikaCore
import SwiftUI

/// The shows you follow. On this device only.
@MainActor @Observable
final class PodcastShelf {
    static let shared = PodcastShelf()
    private(set) var shows: [PodcastShow] = []
    private(set) var notice: String?
    @ObservationIgnored private let url: URL

    private init() {
        let dir = (try? FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                                appropriateFor: nil, create: true)) ?? FileManager.default.temporaryDirectory
        url = dir.appendingPathComponent("podcasts.json")
        guard let data = try? Data(contentsOf: url) else { return }
        if let loaded = try? JSONDecoder().decode([PodcastShow].self, from: data) {
            shows = loaded
        } else {
            let backup = dir.appendingPathComponent("podcasts.unreadable-\(Int(Date().timeIntervalSince1970)).json")
            try? FileManager.default.moveItem(at: url, to: backup)
            notice = "Your shows could not be read. They were kept as \(backup.lastPathComponent)."
        }
    }

    func follows(_ show: PodcastShow) -> Bool { shows.contains { $0.id == show.id } }

    func toggle(_ show: PodcastShow) {
        if follows(show) { shows.removeAll { $0.id == show.id } } else { shows.append(show) }
        shows.sort { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
        do { try JSONEncoder().encode(shows).write(to: url, options: .atomic) }
        catch { notice = "Could not save your shows: \(error.localizedDescription)" }
    }
}

/// Library, Podcasts: go on listening, your shows, and search.
struct PodcastsView: View {
    @State private var player = BookPlayer.shared
    @State private var shelf = PodcastShelf.shared
    @State private var text: String
    @State private var found: [PodcastShow] = []
    @State private var state = Loading.done

    private enum Loading { case busy, done, failed }

    init(text: String = "") { _text = State(initialValue: text) }

    var body: some View {
        withTokens { tk in
            List {
                if text.isEmpty { home(tk) } else { results(tk) }
            }
            .font(tk.body)
            .navigationTitle("Podcasts")
            .searchable(text: $text, prompt: "Show, host, topic or feed address")
            .autocorrectionDisabled()
            .textInputAutocapitalization(.never)
            .task(id: text) {
                guard !text.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                state = .busy
                // Waits until you stop typing.
                try? await Task.sleep(for: .milliseconds(500))
                if !Task.isCancelled { await search() }
            }
        }
    }

    @ViewBuilder private func home(_ tk: Tokens) -> some View {
        let heard = player.shelf.newestFirst.filter { $0.book.kind == .podcast && $0.finishedAt == nil }
        if !heard.isEmpty {
            Section("Go on listening") {
                ForEach(heard.prefix(5)) { b in
                    NavigationLink { BookView(book: b.book, given: b.chapters) } label: {
                        BookRow(book: b.book, detail: "\(b.book.author) · \(BookText.place(b))", tokens: tk)
                    }
                }
            }
        }
        Section {
            if shelf.shows.isEmpty { Text("None yet. Search for a show, then follow it.").foregroundStyle(.secondary) }
            ForEach(shelf.shows) { row($0, tk) }
            if let notice = shelf.notice { CautionLine(text: notice, tokens: tk) }
        } header: {
            Text("Your shows")
        }
        Section {
            ForEach(["Health", "Science", "History", "Nature", "Comedy"], id: \.self) { topic in
                Button(topic) { text = topic }.foregroundStyle(.primary)
            }
        } header: {
            Text("Look around")
        } footer: {
            Text("Searches go to Apple's public podcast directory. Episodes come from each show's own feed. Who you follow stays on this device.")
        }
    }

    @ViewBuilder private func results(_ tk: Tokens) -> some View {
        Section("Results") {
            switch state {
            case .busy:
                HStack(spacing: Space.s2) { ProgressView(); Text("Looking").foregroundStyle(.secondary) }
            case .failed:
                Text("The podcast directory cannot be reached. Check your connection.").foregroundStyle(.secondary)
                Button("Try again") { Task { await search() } }
            case .done:
                if found.isEmpty { Text("No show matches.").foregroundStyle(.secondary) }
                ForEach(found) { row($0, tk) }
            }
        }
    }

    private func row(_ show: PodcastShow, _ tk: Tokens) -> some View {
        NavigationLink { PodcastShowView(show: show) } label: {
            HStack(spacing: Space.s3) {
                PodcastArt(url: show.artwork, size: tk.tapTarget, tokens: tk)
                VStack(alignment: .leading, spacing: 0) {
                    Text(show.title).lineLimit(2)
                    if !show.author.isEmpty { Text(show.author).font(tk.caption).foregroundStyle(.secondary).lineLimit(1) }
                }
            }
            .accessibilityElement(children: .combine)
        }
    }

    private func search() async {
        let query = text.trimmingCharacters(in: .whitespacesAndNewlines)
        // A feed address opens that feed, without any directory.
        if query.contains("://"), let feed = PodcastDirectory.secureURL(query) {
            found = [PodcastShow(feed: feed, title: feed.host() ?? "Feed", author: "Feed address", artwork: nil)]
            state = .done
            return
        }
        state = .busy
        do {
            let url = PodcastDirectory.searchURL(query, country: Locale.current.region?.identifier)
            let (data, _) = try await URLSession.shared.data(from: url)
            guard !Task.isCancelled else { return }
            found = try PodcastDirectory.shows(from: data)
            state = .done
        } catch {
            if !Task.isCancelled { state = .failed }
        }
    }
}

struct PodcastArt: View {
    let url: URL?
    let size: CGFloat
    let tokens: Tokens

    var body: some View {
        AsyncImage(url: url) { $0.resizable().scaledToFill() } placeholder: {
            Color.secondary.opacity(0.15).overlay { Image(systemName: "mic").foregroundStyle(.secondary) }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: tokens.controlRadius / 2, style: .continuous))
        .accessibilityHidden(true)
    }
}

/// One show: follow it and choose an episode.
struct PodcastShowView: View {
    let show: PodcastShow
    @State private var shelf = PodcastShelf.shared
    @State private var player = BookPlayer.shared
    @State private var feed: PodcastFeed.Result?
    @State private var failed = false

    /// What the feed says about itself fills in what the search did not know.
    private var full: PodcastShow {
        guard let feed else { return show }
        let unnamed = show.title.isEmpty || show.author == "Feed address"
        return PodcastShow(feed: show.feed, title: unnamed && !feed.title.isEmpty ? feed.title : show.title,
                           author: unnamed ? feed.author : show.author, artwork: show.artwork ?? feed.artwork)
    }

    var body: some View {
        withTokens { tk in
            let show = full
            List {
                Section {
                    VStack(spacing: Space.s3) {
                        PodcastArt(url: show.artwork, size: 140 * tk.scale, tokens: tk)
                        Text(show.title).font(tk.title).multilineTextAlignment(.center)
                        if !show.author.isEmpty { Text(show.author).foregroundStyle(.secondary).multilineTextAlignment(.center) }
                        AccentButton(title: shelf.follows(show) ? "Following" : "Follow", tokens: tk, enabled: feed != nil || shelf.follows(show)) {
                            shelf.toggle(show)
                        }
                        .accessibilityHint(shelf.follows(show) ? "Stops following" : "")
                    }
                    .frame(maxWidth: .infinity)
                }
                Section("Episodes") {
                    if let feed {
                        if feed.episodes.isEmpty { Text("This show has no episodes with sound.").foregroundStyle(.secondary) }
                        ForEach(feed.episodes) { e in
                            NavigationLink { BookView(book: e.audiobook(of: show), given: [e.chapter]) } label: { row(e, show, tk) }
                        }
                    } else if failed {
                        Text("This show's feed cannot be read now.").foregroundStyle(.secondary)
                        Button("Try again") { Task { await load() } }
                    } else {
                        HStack(spacing: Space.s2) { ProgressView(); Text("Loading episodes").foregroundStyle(.secondary) }
                    }
                }
            }
            .font(tk.body)
            .navigationTitle("Podcast")
            .navigationBarTitleDisplayMode(.inline)
            .task { await load() }
            .refreshable { await load() }
        }
    }

    private func row(_ e: PodcastEpisode, _ show: PodcastShow, _ tk: Tokens) -> some View {
        let heard = player.shelf.book(id: e.audiobook(of: show).id)
        let facts = [e.published?.formatted(date: .abbreviated, time: .omitted),
                     heard.map(BookText.place) ?? (e.seconds > 0 ? DurationText.short(seconds: e.seconds) : nil)].compactMap { $0 }
        return VStack(alignment: .leading, spacing: 0) {
            Text(e.title).lineLimit(3)
            Text(facts.joined(separator: " · ")).font(tk.caption).foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }

    private func load() async {
        failed = false
        let address = show.feed
        // Long feeds take a moment to read: not on the main thread.
        let read = await Task.detached(priority: .userInitiated) { () -> PodcastFeed.Result? in
            guard let (data, _) = try? await URLSession.shared.data(from: address) else { return nil }
            return PodcastFeed.read(data)
        }.value
        if let read { feed = read } else if feed == nil { failed = true }
    }
}
