import SwiftUI
import PonumikaCore
import PonumikaYoga

/// Today, as in the web prototype's calm design (prototype/src/calm.js): the date and a
/// greeting, one card with the figure, a name, a length and one Start, two more ideas,
/// and "All activities". Why, something else and options sit behind three small buttons;
/// a long press on any activity opens its options.
struct TodayView: View {
    let history: HistoryStore
    let customs: CustomActivityStore
    let openProgress: () -> Void
    @State private var running: Launch?
    @State private var options: CatalogEntry?
    /// Opened once the options sheet has gone.
    @State private var afterOptions: Launch?
    @State private var skip = 0
    @State private var showAll = false
    @State private var showWhy = false
    @Environment(\.horizontalSizeClass) private var sizeClass

    struct Launch: Identifiable {
        let id = UUID()
        let plan: RunPlan
        var skipSetup = true
    }

    /// Two tiles across on iPhone; on iPad as many as fit, about the same size.
    private var columns: [GridItem] {
        sizeClass == .regular ? [GridItem(.adaptive(minimum: 150, maximum: 220), spacing: Space.s3)]
            : Array(repeating: GridItem(.flexible(), spacing: Space.s3), count: 2)
    }

    /// One tap starts with the remembered length, the suggested one, or the usual one.
    private func start(_ entry: CatalogEntry, suggested: Int? = nil) {
        running = Launch(plan: RememberedLength.plan(for: entry, suggested: suggested))
    }

    var body: some View {
        withTokens { tk in
            let now = Date()
            let ranked = SuggestionEngine.ranked(now: now, history: history.records)
            let pick = ranked.isEmpty ? nil : ranked[skip % min(ranked.count, 6)]
            let others = ranked.filter { $0.activityID != pick?.activityID }.prefix(2)
                .compactMap { ActivityCatalog.entry(id: $0.activityID) }
            ScrollView {
                VStack(alignment: .leading, spacing: Space.s4) {
                    header(tk, now: now)
                    if let pick, let entry = ActivityCatalog.entry(id: pick.activityID) {
                        hero(entry, pick, tk)
                    }
                    if showAll {
                        everything(tk)
                    } else {
                        LazyVGrid(columns: columns, spacing: Space.s3) {
                            ForEach(others) { tile($0, tk) }
                        }
                    }
                    footer(tk, now: now)
                }
                .padding(.horizontal, Space.s5)
                .padding(.bottom, Space.s6)
                .frame(maxWidth: tk.contentWidth)
                .frame(maxWidth: .infinity)
            }
            .background(Color(.systemGroupedBackground).ignoresSafeArea())
            #if DEBUG
            .onAppear {
                let d = UserDefaults.standard
                if let id = d.string(forKey: "shot.run"), running == nil, let e = ActivityCatalog.entry(id: id) { start(e) }
                if let id = d.string(forKey: "shot.options") { options = ActivityCatalog.entry(id: id) }
                if d.bool(forKey: "shot.all") { showAll = true }
            }
            #endif
            .fullScreenCover(item: $running) { l in
                RunDestination(plan: l.plan, history: history, skipSetup: l.skipSetup)
            }
            .sheet(isPresented: $showWhy) {
                WhySheet(suggestion: pick, tokens: tk).presentationDetents([.medium])
            }
            .sheet(item: $options, onDismiss: {
                running = afterOptions
                afterOptions = nil
            }) { entry in
                OptionsSheet(entry: entry) { afterOptions = $0 }
                    .presentationDetents([.medium, .large])
            }
        }
    }

    private func header(_ tk: Tokens, now: Date) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(now, format: .dateTime.weekday(.wide).month(.wide).day())
                .font(tk.caption).foregroundStyle(.secondary)
            Text(Greeting.text(hour: Calendar.current.component(.hour, from: now)))
                .font(tk.title)
                .accessibilityAddTraits(.isHeader)
        }
        .padding(.top, Space.s4)
    }

    @ViewBuilder private func hero(_ entry: CatalogEntry, _ pick: Suggestion, _ tk: Tokens) -> some View {
        if sizeClass == .regular { wideHero(entry, pick, tk) } else { tallHero(entry, pick, tk) }
    }

    /// iPad: figure, name and Start in one row. Dark from the middle on, where the words are.
    private func wideHero(_ entry: CatalogEntry, _ pick: Suggestion, _ tk: Tokens) -> some View {
        HStack(spacing: Space.s5) {
            ActivityFigure(id: entry.figureID).frame(width: 240, height: 192)
            VStack(alignment: .leading, spacing: 0) {
                Text(entry.name).font(tk.title).accessibilityAddTraits(.isHeader)
                if let line = length(entry, pick) {
                    Text(line).font(tk.body).foregroundStyle(tk.onGradientSecondary)
                }
            }
            .foregroundStyle(tk.onGradient)
            Spacer(minLength: 0)
            startButton(entry, pick, tk).frame(maxWidth: 240)
        }
        .padding(.horizontal, Space.s5)
        .padding(.top, Space.s6)
        .padding(.bottom, Space.s4)
        .frame(maxWidth: .infinity)
        .background(LinearGradient(stops: Legibility.heroStops(top: entry.gradient.top, bottom: entry.gradient.bottom)
                        .map { .init(color: Color(hex: $0.hex), location: $0.location == Legibility.heroTextStart ? 0.4 : $0.location) },
                                   startPoint: .leading, endPoint: .trailing),
                    in: RoundedRectangle(cornerRadius: tk.cardRadius, style: .continuous))
        .overlay(alignment: .topTrailing) { tools(entry, tk) }
    }

    private func startButton(_ entry: CatalogEntry, _ pick: Suggestion, _ tk: Tokens) -> some View {
        Button { start(entry, suggested: pick.minutes) } label: {
            Text("Start").font(tk.bodyStrong)
                .foregroundStyle(tk.inkOnWhite(for: entry))
                .frame(maxWidth: .infinity, minHeight: tk.ctaHeight)
                .background(tk.onGradient, in: Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Start \(entry.name)")
    }

    private func tools(_ entry: CatalogEntry, _ tk: Tokens) -> some View {
        HStack(spacing: 0) {
            tool("info.circle", "Why this", tk) { showWhy = true }
            tool("arrow.left.arrow.right", "Something else", tk) { skip += 1 }
            tool("ellipsis", "Options", tk) { options = entry }
        }
        .padding(Space.s2)
    }

    private func tallHero(_ entry: CatalogEntry, _ pick: Suggestion, _ tk: Tokens) -> some View {
        FigureCard(entry: entry, title: entry.name, line: length(entry, pick), headroom: Space.s5, tokens: tk) {
            startButton(entry, pick, tk).padding(.top, Space.s3)
        }
        .overlay(alignment: .topTrailing) { tools(entry, tk) }
    }

    private func length(_ entry: CatalogEntry, _ pick: Suggestion) -> String? {
        if entry.id == "str" { return nil }
        // These two have their own length: say what Start will really do.
        if entry.id == "yoga" { return YogaPick.routine(minutes: pick.minutes).map { "\($0.minutes) min" } }
        if entry.id == "box" { return "\(BoxingPlan.totalSeconds(BoxingStore.load()) / 60) min" }
        return RememberedLength.stored(entry.id) == -1 ? "Until you end" : "\(pick.minutes) min"
    }

    private func tool(_ symbol: String, _ label: String, _ tk: Tokens, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol).font(tk.body)
                .foregroundStyle(tk.onGradient)
                .frame(width: 36, height: 36)
                .background(.black.opacity(0.28), in: Circle())
                .frame(minWidth: tk.tapTarget, minHeight: tk.tapTarget)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }

    private func everything(_ tk: Tokens) -> some View {
        ForEach(ActivityCatalog.groups) { section in
            Text(section.group.title.uppercased())
                .font(tk.captionStrong).foregroundStyle(.secondary)
                .accessibilityAddTraits(.isHeader)
            LazyVGrid(columns: columns, spacing: Space.s3) {
                ForEach(section.entries) { tile($0, tk) }
                ForEach(customs.items.filter { $0.category == section.group }) { a in
                    ActivityTile(entry: a.entry, tokens: tk) {
                        running = Launch(plan: RunPlan(entry: a.entry, minutes: a.minutes, openEnded: a.openEnded))
                    } options: { options = a.entry }
                }
            }
        }
    }

    private func tile(_ entry: CatalogEntry, _ tk: Tokens) -> some View {
        ActivityTile(entry: entry, tokens: tk) { start(entry) } options: { options = entry }
    }

    private func footer(_ tk: Tokens, now: Date) -> some View {
        let seconds = history.records.filter { Calendar.current.isDate($0.startedAt, inSameDayAs: now) }
            .reduce(0) { $0 + $1.seconds }
        return HStack {
            Button(showAll ? "Show less" : "All activities") { showAll.toggle() }
                .frame(minHeight: tk.tapTarget)
            Spacer()
            if seconds > 0 {
                Button("\(max(1, seconds / 60)) min today", action: openProgress)
                    .frame(minHeight: tk.tapTarget)
            }
        }
        .font(tk.captionStrong)
        .foregroundStyle(tk.accent)
        .padding(.horizontal, Space.s2)
    }
}

/// The length kept from last time ("setup.length.<id>": minutes, or -1 for "until I end").
enum RememberedLength {
    static func key(_ id: String) -> String { "setup.length.\(id)" }

    static func stored(_ id: String) -> Int { UserDefaults.standard.integer(forKey: key(id)) }

    static func plan(for entry: CatalogEntry, suggested: Int? = nil) -> RunPlan {
        let kept = stored(entry.id)
        if kept == -1 { return RunPlan(entry: entry, openEnded: true) }
        return RunPlan(entry: entry, minutes: suggested ?? (kept > 0 ? kept : nil))
    }
}

/// Options, as in the prototype: the figure, a length, what to listen to, and Start.
/// Everything else is behind "More options".
struct OptionsSheet: View {
    let entry: CatalogEntry
    let open: (TodayView.Launch) -> Void
    @State private var length: Int
    @State private var boxing = BoxingStore.load()
    @AppStorage("run.music") private var music = false
    @AppStorage(YogaPick.key) private var routine = ""
    @Environment(\.dismiss) private var dismiss

    init(entry: CatalogEntry, open: @escaping (TodayView.Launch) -> Void) {
        self.entry = entry
        self.open = open
        let kept = RememberedLength.stored(entry.id)
        _length = State(initialValue: kept != 0 ? kept : ActivityCatalog.defaultMinutes(for: entry.id))
    }

    private var hasLength: Bool { entry.mode != .voice && !["str", "yoga", "box", "med"].contains(entry.id) }

    /// The usual lengths, plus whatever is kept when it is another one.
    private var lengths: [Int] {
        let usual = [15, 30, 45, 60]
        return (length > 0 && !usual.contains(length) ? (usual + [length]).sorted() : usual) + [-1]
    }

    var body: some View {
        withTokens { tk in
            ScrollView {
                VStack(alignment: .leading, spacing: Space.s3) {
                    FigureCard(entry: entry, title: entry.name, figureWidth: 110, tokens: tk)
                    if hasLength {
                        Text("Length").font(tk.captionStrong).foregroundStyle(.secondary)
                        Picker("Length", selection: $length) {
                            ForEach(lengths, id: \.self) { m in
                                Text(m == -1 ? "∞" : "\(m)")
                                    .accessibilityLabel(m == -1 ? "Until I end" : "\(m) minutes").tag(m)
                            }
                        }
                        .pickerStyle(.segmented)
                        .onChange(of: length) { _, new in
                            UserDefaults.standard.set(new, forKey: RememberedLength.key(entry.id))
                        }
                    }
                    if entry.id == "box" { boxingRows(tk) }
                    if entry.id == "yoga", let library = YogaPick.library {
                        HStack {
                            Text("Routine").font(tk.body)
                            Spacer()
                            Picker("Routine", selection: $routine) {
                                Text("Automatic").tag("")
                                ForEach(library.routines) { Text("\($0.title), \($0.minutes) min").tag($0.id) }
                            }
                        }
                    }
                    if !["str", "yoga", "box"].contains(entry.id), entry.mode != .voice {
                        Text("With").font(tk.captionStrong).foregroundStyle(.secondary)
                        Picker("With", selection: $music) {
                            Text("Music").tag(true)
                            Text("Quiet").tag(false)
                        }
                        .pickerStyle(.segmented)
                    }
                    if entry.mode != .voice {
                        Button("More options") { leave(skipSetup: false) }
                            .font(tk.bodyStrong).foregroundStyle(tk.accent)
                            .frame(maxWidth: .infinity, minHeight: tk.tapTarget)
                    }
                    Button { leave(skipSetup: true) } label: {
                        Text("Start").font(tk.bodyStrong)
                            .foregroundStyle(Color(.systemBackground))
                            .frame(maxWidth: .infinity, minHeight: tk.ctaHeight)
                            .background(tk.accent, in: Capsule())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Start \(entry.name)")
                }
                .padding(Space.s4)
            }
        }
    }

    @ViewBuilder private func boxingRows(_ tk: Tokens) -> some View {
        Text("Routine").font(tk.captionStrong).foregroundStyle(.secondary)
        Picker("Routine", selection: $boxing.kind) {
            ForEach(BoxingRoutineKind.allCases, id: \.self) { Text($0.title).tag($0) }
        }
        .pickerStyle(.segmented)
        Text("Round").font(tk.captionStrong).foregroundStyle(.secondary)
        Picker("Round", selection: $boxing.roundSeconds) {
            Text("2 min").tag(120)
            Text("3 min").tag(180)
        }
        .pickerStyle(.segmented)
        Text("Rest").font(tk.captionStrong).foregroundStyle(.secondary)
        Picker("Rest", selection: $boxing.restSeconds) {
            Text("30 s").tag(30)
            Text("1 min").tag(60)
        }
        .pickerStyle(.segmented)
        .onChange(of: boxing) { _, new in BoxingStore.save(new) }
    }

    private func leave(skipSetup: Bool) {
        let plan = RememberedLength.plan(for: entry, suggested: hasLength && length > 0 ? length : nil)
        open(TodayView.Launch(plan: plan, skipSetup: skipSetup))
        dismiss()
    }
}

private struct WhySheet: View {
    let suggestion: Suggestion?
    let tokens: Tokens
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text(suggestion?.why ?? "It fits the time of day and your recent activity.")
                }
                Section("What Ponumika looks at") {
                    Text("Time of day, what you usually do around now, what you did today and yesterday, and rest after hard days.")
                }
                Section {
                    CautionLine(text: "The picks have no source yet. They come from your own habits.", tokens: tokens)
                } footer: {
                    Text("Everything is worked out on this device. Nothing is uploaded.")
                }
            }
            .navigationTitle("Why this?")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
        }
    }
}

/// A square with the figure and the name. Tap to start, press and hold for options.
private struct ActivityTile: View {
    let entry: CatalogEntry
    let tokens: Tokens
    let action: () -> Void
    let options: () -> Void

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            LinearGradient(colors: [Color(hex: entry.gradient.top), Color(hex: entry.gradient.bottom)],
                           startPoint: .top, endPoint: .bottom)
            ActivityFigure(id: entry.figureID)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.top, Space.s1)
                .padding(.bottom, Space.s6)
            LinearGradient(colors: [.clear, .black.opacity(0.7)], startPoint: .center, endPoint: .bottom)
            Text(entry.name)
                .font(tokens.bodyStrong)
                .lineLimit(1).minimumScaleFactor(0.7)
                .foregroundStyle(tokens.onGradient)
                .padding(Space.s3)
        }
        .aspectRatio(1, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: tokens.cardRadius, style: .continuous))
        .contentShape(Rectangle())
        .onTapGesture(perform: action)
        .onLongPressGesture(minimumDuration: 0.48, perform: options)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(entry.name)
        .accessibilityHint(entry.summary)
        .accessibilityAddTraits(.isButton)
        .accessibilityAction(.default, action)
        .accessibilityAction(named: "Options", options)
    }
}
