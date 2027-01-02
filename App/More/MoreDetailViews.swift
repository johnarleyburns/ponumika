import SwiftUI
import UniformTypeIdentifiers
import PonumikaCore
import PonumikaYoga

/// Lengths the setup screen remembers ("Use these settings next time"), with a way to forget them.
struct ActivityDefaultsView: View {
    @State private var tick = 0

    private static func key(_ id: String) -> String { RememberedLength.key(id) }

    static func rememberedCount() -> Int {
        ActivityCatalog.all.filter { UserDefaults.standard.integer(forKey: key($0.id)) != 0 }.count
    }

    private func label(_ stored: Int) -> String { stored == -1 ? "Until I end" : "\(stored) min" }

    var body: some View {
        withTokens { tk in
            let remembered = ActivityCatalog.all.filter { UserDefaults.standard.integer(forKey: Self.key($0.id)) != 0 }
            List {
                if remembered.isEmpty {
                    Text("Nothing saved yet. Press and hold an activity on Today to choose its length.")
                        .font(tk.body).foregroundStyle(.secondary)
                } else {
                    Section("Skips the length question next time") {
                        ForEach(remembered) { e in
                            HStack {
                                Text(e.name).font(tk.body)
                                Spacer()
                                Text(label(UserDefaults.standard.integer(forKey: Self.key(e.id))))
                                    .font(tk.body).foregroundStyle(.secondary)
                            }
                            .swipeActions { Button("Forget") { forget(e.id) } }
                        }
                    }
                    Section {
                        Button("Forget all", role: .destructive) { remembered.forEach { forget($0.id) } }
                    }
                }
            }
            .id(tick)
            .navigationTitle("Saved settings")
        }
    }

    private func forget(_ id: String) {
        UserDefaults.standard.removeObject(forKey: Self.key(id))
        tick += 1
    }
}

/// Browse yoga routines and poses.
struct YogaBrowserView: View {
    private let library = try? YogaLibrary.bundled()

    var body: some View {
        withTokens { tk in
            if let library {
                List {
                    Section("Routines") {
                        ForEach(library.routines) { r in
                            VStack(alignment: .leading, spacing: 2) {
                                Text(r.title).font(tk.body)
                                Text([r.minutes > 0 ? "\(r.minutes) min" : nil, r.level.isEmpty ? nil : r.level]
                                    .compactMap { $0 }.joined(separator: ", "))
                                    .font(tk.caption).foregroundStyle(.secondary)
                            }
                        }
                    }
                    Section("Poses") {
                        ForEach(library.allPoses) { p in
                            NavigationLink {
                                YogaPoseView(pose: p)
                            } label: {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(p.name).font(tk.body)
                                    if !p.sanskrit.isEmpty {
                                        Text(p.sanskrit).font(tk.caption).foregroundStyle(.secondary)
                                    }
                                }
                            }
                        }
                    }
                    Section { Text(YogaLibrary.credit).font(tk.caption).foregroundStyle(.secondary) }
                }
                .navigationTitle("Yoga library")
            } else {
                Text("The yoga library could not be loaded.").font(tk.body)
            }
        }
    }
}

struct YogaPoseView: View {
    let pose: YogaPose

    var body: some View {
        withTokens { tk in
            List {
                if !pose.description.isEmpty { Section { Text(pose.description).font(tk.body) } }
                if !pose.breathCue.isEmpty { Section("Breath") { Text(pose.breathCue).font(tk.body) } }
                if !pose.alignmentCues.isEmpty {
                    Section("Alignment") { ForEach(pose.alignmentCues, id: \.self) { Text($0).font(tk.body) } }
                }
                if !pose.avoidIf.isEmpty {
                    Section("Avoid if") { ForEach(pose.avoidIf, id: \.self) { Text($0).font(tk.body) } }
                }
            }
            .navigationTitle(pose.name)
        }
    }
}

/// Your history as a JSON file you can keep. Nothing leaves the device unless you share it.
struct DataView: View {
    let history: HistoryStore
    @State private var exportURL: URL?
    @AppStorage("export.routes") private var withRoutes = true
    @AppStorage("download.wifi") private var wifiOnly = true
    @State private var choosing = false
    @State private var found: HistoryImport?
    @State private var message: String?

    var body: some View {
        withTokens { tk in
            List {
                Section {
                    HStack {
                        Text("Sessions").font(tk.body)
                        Spacer()
                        Text("\(history.records.count)").font(tk.body).foregroundStyle(.secondary)
                    }
                }
                Section("Export") {
                    if let exportURL {
                        ShareLink(item: exportURL) { Label("Export history (JSON)", systemImage: "square.and.arrow.up") }
                    } else {
                        Text("Nothing to export yet.").font(tk.body).foregroundStyle(.secondary)
                    }
                    Toggle("Include routes", isOn: $withRoutes).font(tk.body)
                    Text("Routes show where you walked, which can include your home. Turn this off before you share the file with someone.")
                        .font(tk.caption).foregroundStyle(.secondary)
                    Text("A plain JSON file of every session. Your history stays on this device unless you share it.")
                        .font(tk.caption).foregroundStyle(.secondary)
                }
                Section {
                    Button { choosing = true } label: {
                        Label("Import history (JSON)", systemImage: "square.and.arrow.down")
                    }
                    if let message { Text(message).font(tk.body) }
                } header: {
                    Text("Import")
                } footer: {
                    Text("Adds the sessions from a file exported here. Nothing you already have is changed.")
                }
                Section("Downloads") {
                    Toggle("Download on Wi-Fi only", isOn: $wifiOnly).font(tk.body)
                }
            }
            .navigationTitle("Data")
            .fileImporter(isPresented: $choosing, allowedContentTypes: [.json]) { read($0) }
            .confirmationDialog(found.map { "Add \($0.new.count) session\($0.new.count == 1 ? "" : "s") to your history?" } ?? "",
                                isPresented: Binding(get: { found != nil }, set: { if !$0 { found = nil } }),
                                titleVisibility: .visible, presenting: found) { item in
                Button("Add") {
                    for (id, route) in item.routes { try? RouteStorage.app.save(route: route, id: id) }
                    message = history.add(contentsOf: item.new)
                        ? "Added \(item.new.count). " + skipped(item)
                        : "Could not save, so nothing was added."
                }
                Button("Cancel", role: .cancel) {}
            } message: { item in
                Text(skipped(item))
            }
            .task(id: "\(history.records.count) \(withRoutes)") { exportURL = makeExport() }
        }
    }

    private func read(_ result: Result<URL, any Error>) {
        message = nil
        guard case .success(let url) = result else { return }
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        guard let data = try? Data(contentsOf: url),
              let item = try? HistoryImport(data: data, existing: history.records, now: Date()) else {
            message = "That is not a Ponumika history file."
            return
        }
        if item.new.isEmpty { message = "Nothing new in that file. " + skipped(item) } else { found = item }
    }

    private func skipped(_ item: HistoryImport) -> String {
        var parts: [String] = []
        if item.duplicates > 0 { parts.append("\(item.duplicates) already in your history.") }
        if item.rejected > 0 { parts.append("\(item.rejected) could not be read.") }
        return parts.joined(separator: " ")
    }

    private func makeExport() -> URL? {
        guard !history.records.isEmpty else { return nil }
        let enc = JSONEncoder()
        enc.outputFormatting = [.sortedKeys]
        enc.dateEncodingStrategy = .iso8601
        let entries = history.records.map { r in
            HistoryExportEntry(record: r, route: withRoutes ? RouteStorage.app.route(id: r.id) : nil)
        }
        guard let data = try? enc.encode(entries) else { return nil }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("ponumika-history.json")
        do { try data.write(to: url, options: .atomic) } catch { return nil }
        return url
    }
}

/// Every source a tip can cite.
struct SourcesView: View {
    static let items: [TipSource] = (Array(TipLibrary.sources.values) + FitnessTest.allCases.compactMap(\.source)
        + RacePlan.science.map(\.source)).sorted { $0.title < $1.title }

    var body: some View {
        withTokens { tk in
            List {
                Section {
                    Text("Every tip shows its source. A tip with no source says so.")
                        .font(tk.caption).foregroundStyle(.secondary)
                }
                Section {
                    ForEach(Self.items, id: \.title) { s in
                        if let url = s.url {
                            Link(destination: url) { Text(s.title).font(tk.body) }
                        } else {
                            Text(s.title).font(tk.body)
                        }
                    }
                }
            }
            .navigationTitle("Research")
        }
    }
}

/// About: a figure, the name, four rows.
struct AboutView: View {
    let supporter: SupporterStore

    private var version: String {
        let info = Bundle.main.infoDictionary
        return "\(info?["CFBundleShortVersionString"] as? String ?? "") (\(info?["CFBundleVersion"] as? String ?? ""))"
    }

    var body: some View {
        withTokens { tk in
            List {
                if let yoga = ActivityCatalog.entry(id: "yoga") {
                    Section {
                        FigureCard(entry: yoga, title: "Ponumika", line: "by Parso", figureWidth: 200, tokens: tk)
                            .listRowInsets(EdgeInsets())
                    }
                }
                Section {
                    NavigationLink { SupporterView(store: supporter) } label: {
                        DoorLabel(symbol: "heart", title: "Supporter badge",
                                  detail: supporter.isSupporter ? "Thank you" : nil, tokens: tk)
                    }
                    NavigationLink { PrinciplesView() } label: { DoorLabel(symbol: "lock", title: "Principles", tokens: tk) }
                    NavigationLink { CreditsView() } label: {
                        DoorLabel(symbol: "books.vertical", title: "Evidence and credits", tokens: tk)
                    }
                    NavigationLink { PleaseNoteView() } label: { DoorLabel(symbol: "cross.case", title: "Please note", tokens: tk) }
                } footer: {
                    Text("Version \(version)")
                }
            }
            .navigationTitle("About")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

private struct PrinciplesView: View {
    var body: some View {
        withTokens { tk in
            List {
                Section("Privacy") {
                    Text("No account, no tracking, no ads. Everything stays on this device. Two things use the internet. Music, which you turn on yourself, streams from archive.org: public domain, CC0 and CC BY only. Route maps are drawn by Apple Maps, which fetches the map for the area shown; your recorded route stays on your own devices. If you allow it, exercise on the Watch shows your heart rate and is saved, with its route, to Apple Health.")
                }
                Section("Licence") {
                    Text("GPL-3.0-or-later, with an App Store exception. The source is public.")
                }
            }
            .font(tk.body)
            .navigationTitle("Principles")
        }
    }
}

private struct PleaseNoteView: View {
    var body: some View {
        withTokens { tk in
            List {
                Text("Guidance is general information, not medical advice. Check with a clinician before starting a new exercise program, especially intense intervals, inversions, backbends or hot yoga. Stop if something hurts.")
                    .font(tk.body)
            }
            .navigationTitle("Please note")
        }
    }
}

/// Optional one-time contribution. Unlocks nothing; adds a badge.
struct SupporterView: View {
    let store: SupporterStore

    var body: some View {
        withTokens { tk in
            List {
                Section {
                    Text("Ponumika is free, with no ads, accounts or tracking, and every feature is open to everyone. If it helps you, you can contribute once. It unlocks nothing; it adds a Supporter badge.")
                        .font(tk.body)
                }
                Section {
                    if store.isSupporter {
                        Label("Supporter. Thank you.", systemImage: "heart.fill").font(tk.bodyStrong)
                    } else {
                        Button {
                            Task { await store.buy() }
                        } label: {
                            HStack {
                                Text("Contribute once").font(tk.bodyStrong)
                                Spacer()
                                Text(store.product?.displayPrice ?? "").font(tk.body).foregroundStyle(.secondary)
                            }
                        }
                        .disabled(store.busy)
                        Button("Restore purchase") { Task { await store.restore() } }
                            .font(tk.body)
                            .disabled(store.busy)
                    }
                } footer: {
                    if let m = store.message { Text(m) }
                }
            }
            .navigationTitle("Supporter")
            .task { await store.refresh() }
        }
    }
}
