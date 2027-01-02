import PonumikaCore
import SwiftUI

/// Library, Read with AI: your books, then the most read, or a search.
struct ReadBooksView: View {
    @State var text = ""
    @State private var reader = BookReader.shared
    @State private var found: [ReadingBook] = []
    @State private var state = Loading.busy
    private enum Loading { case busy, done, failed }

    var body: some View {
        withTokens { tk in
            List {
                if text.isEmpty, !reader.places.isEmpty {
                    Section("Your books") {
                        ForEach(reader.places) { p in row(p.book, detail: p.progress, tk) }
                    }
                }
                Section {
                    switch state {
                    case .busy: HStack(spacing: Space.s2) { ProgressView(); Text("Looking").foregroundStyle(.secondary) }
                    case .failed:
                        Text("Project Gutenberg cannot be reached now.").foregroundStyle(.secondary)
                        Button("Try again") { Task { await search() } }
                    case .done:
                        if found.isEmpty { Text("No book matches.").foregroundStyle(.secondary) }
                        ForEach(found) { row($0, detail: nil, tk) }
                    }
                } header: {
                    Text(text.isEmpty ? "Most read" : "Results")
                } footer: {
                    Text("Whole books from Project Gutenberg, read aloud by the voices on your device. Nothing you read is sent anywhere. They are in the public domain in the United States; elsewhere, your country's rules apply.")
                }
            }
            .font(tk.body)
            .navigationTitle("Read with AI")
            .searchable(text: $text, prompt: "Title or author")
            .autocorrectionDisabled()
            .task(id: text) { await search() }
        }
    }

    private func row(_ b: ReadingBook, detail: String?, _ tk: Tokens) -> some View {
        NavigationLink { BookReaderView(book: b) } label: {
            VStack(alignment: .leading, spacing: 0) {
                Text(b.title).lineLimit(2)
                Text([b.author, detail].compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: " · "))
                    .font(tk.caption).foregroundStyle(.secondary).lineLimit(1)
            }
            .accessibilityElement(children: .combine)
        }
    }

    private func search() async {
        state = .busy
        if !text.isEmpty { try? await Task.sleep(for: .milliseconds(500)) }
        guard !Task.isCancelled else { return }
        var request = URLRequest(url: Gutenberg.searchURL(text))
        request.setValue("Ponumika (https://parso.guru)", forHTTPHeaderField: "User-Agent")
        guard let (data, answer) = try? await URLSession.shared.data(for: request),
              (answer as? HTTPURLResponse)?.statusCode == 200 else {
            if !Task.isCancelled { state = .failed }
            return
        }
        guard !Task.isCancelled else { return }
        found = Gutenberg.books(fromSearch: data)
        state = .done
    }
}

/// The text with the sentence being read marked. Tap a sentence to go there.
struct BookReaderView: View {
    let book: ReadingBook
    @State private var reader = BookReader.shared
    @State private var removing = false
    @State private var speed = BookReader.shared.speed
    @State private var voiceID = ""
    @Environment(\.dismiss) private var dismiss

    private var isOpen: Bool { reader.book == book && reader.text != nil }

    var body: some View {
        withTokens { tk in
            Group {
                if isOpen, let text = reader.text { page(text, tk) }
                else if let message = reader.message {
                    VStack(spacing: Space.s3) {
                        CautionLine(text: message, tokens: tk)
                        Button("Try again") { Task { await reader.open(book) } }
                    }
                    .padding(Space.s4)
                    .frame(maxHeight: .infinity)
                } else {
                    VStack(spacing: Space.s2) { ProgressView(); Text("Opening the book").font(tk.body).foregroundStyle(.secondary) }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .safeAreaInset(edge: .bottom) { if isOpen { controls(tk) } }
            .navigationTitle(book.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        if let page = book.pageURL { Link("Project Gutenberg page", destination: page) }
                        if reader.place(book.id) != nil { Button("Remove from your books", role: .destructive) { removing = true } }
                    } label: { Image(systemName: "ellipsis").accessibilityLabel("More") }
                }
            }
            .confirmationDialog("Remove \(book.title)? Your place in it is forgotten.", isPresented: $removing, titleVisibility: .visible) {
                Button("Remove", role: .destructive) { reader.remove(book.id); dismiss() }
            }
        }
        .task {
            await reader.open(book)
            voiceID = reader.voice?.identifier ?? ""
        }
    }

    private func page(_ text: ReadingText, _ tk: Tokens) -> some View {
        let here = text.paragraph(of: reader.sentence)
        return ScrollViewReader { scroll in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: Space.s3) {
                    Text(book.author).font(tk.caption).foregroundStyle(.secondary)
                    ForEach(text.paragraphs.indices, id: \.self) { p in
                        Text(styled(text, p, now: p == here ? reader.sentence : nil, tk))
                            .font(tk.body).lineSpacing(Space.s1)
                            .tint(.primary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .id(p)
                    }
                }
                .padding(Space.s4)
            }
            .environment(\.openURL, OpenURLAction { url in
                if let n = url.host().flatMap(Int.init) { reader.go(to: n) }
                return .handled
            })
            .onAppear { if here > 0 { scroll.scrollTo(here, anchor: .center) } }
            .onChange(of: here) { _, p in scroll.scrollTo(p, anchor: .center) }
        }
    }

    /// Each sentence is a link, so a tap knows which one it was.
    private func styled(_ text: ReadingText, _ p: Int, now: Int?, _ tk: Tokens) -> AttributedString {
        var out = AttributedString()
        for (k, words) in text.paragraphs[p].enumerated() {
            let n = text.starts[p] + k
            var s = AttributedString(words)
            s.link = URL(string: "sentence://\(n)")
            s.foregroundColor = .primary
            if n == now { s.backgroundColor = tk.accent.opacity(0.3) }
            out += s
            if k < text.paragraphs[p].count - 1, !words.hasSuffix("\n") { out += AttributedString(" ") }
        }
        return out
    }

    private func controls(_ tk: Tokens) -> some View {
        VStack(spacing: Space.s2) {
            if let message = reader.message { CautionLine(text: message, tokens: tk) }
            HStack(spacing: Space.s5) {
                icon("backward.fill", "Previous sentence", tk) { reader.go(to: reader.sentence - 1) }
                Button { reader.toggle() } label: {
                    Image(systemName: reader.isReading ? "pause.fill" : "play.fill").font(tk.title)
                        .foregroundStyle(Color(.systemBackground))
                        .frame(width: tk.ctaHeight * 1.2, height: tk.ctaHeight * 1.2)
                        .background(tk.accent, in: Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(reader.isReading ? "Pause" : "Read aloud")
                icon("forward.fill", "Next sentence", tk) { reader.go(to: reader.sentence + 1) }
            }
            HStack {
                Picker("Speed", selection: $speed) {
                    ForEach(BookReader.speeds, id: \.self) { Text("\($0.formatted())×").tag($0) }
                }
                .pickerStyle(.segmented)
                .onChange(of: speed) { _, v in reader.setSpeed(v) }
                Picker("Voice", selection: $voiceID) {
                    ForEach(reader.voices, id: \.identifier) { v in
                        Text(v.quality == .default ? v.name : "\(v.name) (better)").tag(v.identifier)
                    }
                }
                .onChange(of: voiceID) { old, v in if !old.isEmpty, !v.isEmpty { reader.setVoice(v) } }
            }
        }
        .padding(.horizontal, Space.s4)
        .padding(.vertical, Space.s2)
        .background(.bar)
    }

    private func icon(_ symbol: String, _ label: String, _ tk: Tokens, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol).font(tk.title).frame(minWidth: tk.tapTarget, minHeight: tk.tapTarget).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .foregroundStyle(tk.accent)
        .accessibilityLabel(label)
    }
}
