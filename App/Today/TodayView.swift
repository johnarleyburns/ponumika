import SwiftUI
import PonumikaCore

/// Today, as in the web prototype: the date and greeting, one suggestion with a
/// white Start and "Something else", what you have done today, then two more
/// ideas and "See all" for every activity under its heading.
struct TodayView: View {
    let history: HistoryStore
    let customs: CustomActivityStore
    @State private var running: RunPlan?
    @State private var preferredMinutes: Int?
    @State private var skip = 0
    @State private var showAll = false
    @State private var showWhy = false

    private var columns: [GridItem] {
        let gap = Space.s3
        return [GridItem(.flexible(), spacing: gap), GridItem(.flexible(), spacing: gap)]
    }

    private func open(_ entry: CatalogEntry, minutes: Int? = nil, openEnded: Bool = false) {
        preferredMinutes = minutes
        running = RunPlan(entry: entry, minutes: minutes, openEnded: openEnded)
    }

    var body: some View {
        withTokens { tk in
            let now = Date()
            let ranked = SuggestionEngine.ranked(now: now, history: history.records)
            let pick = ranked.isEmpty ? nil : ranked[skip % min(ranked.count, 6)]
            let others = ranked.filter { $0.activityID != pick?.activityID }.prefix(2)
            ScrollView {
                VStack(alignment: .leading, spacing: Space.s4) {
                    header(tk, now: now)
                    if let pick, let entry = ActivityCatalog.entry(id: pick.activityID) {
                        HeroCard(entry: entry, suggestion: pick, tokens: tk,
                                 start: { open(entry, minutes: pick.minutes) },
                                 why: { showWhy = true },
                                 next: { skip += 1 })
                    }
                    soFar(tk, now: now)
                    HStack {
                        Text("OR CHOOSE ANYTHING").font(tk.captionStrong).foregroundStyle(.secondary)
                            .accessibilityAddTraits(.isHeader)
                        Spacer()
                        Button(showAll ? "Show less" : "See all \(ActivityCatalog.all.count + customs.items.count)") { showAll.toggle() }
                            .font(tk.captionStrong)
                            .frame(minHeight: tk.tapTarget)
                    }
                    .padding(.top, Space.s2)
                    if showAll {
                        ForEach(ActivityCatalog.groups) { section in
                            let mine = customs.items.filter { $0.category == section.group }
                            Text(section.group.title.uppercased())
                                .font(tk.captionStrong)
                                .foregroundStyle(.secondary)
                                .accessibilityAddTraits(.isHeader)
                            LazyVGrid(columns: columns, spacing: Space.s3) {
                                ForEach(section.entries) { entry in
                                    ActivityTile(entry: entry, tokens: tk) { open(entry) }
                                }
                                ForEach(mine) { a in
                                    ActivityTile(entry: a.entry, tokens: tk) { open(a.entry, minutes: a.minutes, openEnded: a.openEnded) }
                                }
                            }
                        }
                    } else {
                        LazyVGrid(columns: columns, spacing: Space.s3) {
                            ForEach(Array(others), id: \.activityID) { s in
                                if let entry = ActivityCatalog.entry(id: s.activityID) {
                                    ActivityTile(entry: entry, tokens: tk) { open(entry) }
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, Space.s4)
                .padding(.bottom, Space.s6)
                .frame(maxWidth: tk.contentWidth)
                .frame(maxWidth: .infinity)
            }
            .background(Color(.systemGroupedBackground).ignoresSafeArea())
            .fullScreenCover(item: $running) { plan in
                RunDestination(plan: plan, history: history, preferredMinutes: preferredMinutes)
            }
            .sheet(isPresented: $showWhy) {
                WhySheet(suggestion: pick, tokens: tk)
                    .presentationDetents([.medium])
            }
        }
    }

    private func header(_ tk: Tokens, now: Date) -> some View {
        let hour = Calendar.current.component(.hour, from: now)
        return VStack(alignment: .leading, spacing: Space.s1) {
            Text(now, format: .dateTime.weekday(.wide).month(.wide).day())
                .font(tk.captionStrong)
                .textCase(.uppercase)
                .foregroundStyle(.secondary)
            Text(Greeting.text(hour: hour))
                .font(tk.title)
                .accessibilityAddTraits(.isHeader)
            Text(SuggestionEngine.contextLine(now: now, history: history.records))
                .font(tk.body)
                .foregroundStyle(.secondary)
        }
        .padding(.top, Space.s4)
    }

    private func soFar(_ tk: Tokens, now: Date) -> some View {
        let today = history.records.filter { Calendar.current.isDate($0.startedAt, inSameDayAs: now) }
        return VStack(alignment: .leading, spacing: Space.s2) {
            Text("TODAY SO FAR").font(tk.captionStrong).foregroundStyle(.secondary)
                .accessibilityAddTraits(.isHeader)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Space.s2) {
                    if today.isEmpty {
                        chip(tk, title: "Nothing yet today", detail: "your first one counts", done: false)
                    }
                    ForEach(today) { r in
                        chip(tk, title: ActivityCatalog.entry(id: r.activityID)?.name ?? customs.entry(id: r.activityID)?.name ?? "Activity",
                             detail: "\(max(1, r.seconds / 60)) min", done: true)
                    }
                }
            }
        }
    }

    private func chip(_ tk: Tokens, title: String, detail: String, done: Bool) -> some View {
        HStack(spacing: Space.s1) {
            if done { Image(systemName: "checkmark").foregroundStyle(tk.accent) }
            Text(title).font(tk.captionStrong)
            Text(detail).font(tk.caption).foregroundStyle(.secondary)
        }
        .padding(.horizontal, Space.s3)
        .frame(minHeight: tk.compactHeight)
        .background(Color(.secondarySystemGroupedBackground), in: Capsule())
        .accessibilityElement(children: .combine)
    }
}

/// The one suggestion: what, why, a white Start and "Something else".
private struct HeroCard: View {
    let entry: CatalogEntry
    let suggestion: Suggestion
    let tokens: Tokens
    let start: () -> Void
    let why: () -> Void
    let next: () -> Void

    var body: some View {
        ZStack(alignment: .topTrailing) {
            ActivityFigure(id: entry.figureID)
                .frame(maxWidth: 180 * tokens.scale, maxHeight: 150 * tokens.scale)
                .padding(Space.s4)
            VStack(alignment: .leading, spacing: Space.s2) {
                Text("SUGGESTED FOR YOU").font(tokens.captionStrong).foregroundStyle(tokens.onGradientSecondary)
                Text(suggestion.title).font(tokens.title).foregroundStyle(tokens.onGradient)
                Text(suggestion.why).font(tokens.caption).foregroundStyle(tokens.onGradientSecondary)
                Spacer(minLength: Space.s6)
                Button(action: why) {
                    Text("Why this? No source yet.").font(tokens.caption)
                        .frame(minHeight: tokens.tapTarget, alignment: .leading)
                }
                .buttonStyle(.plain)
                .foregroundStyle(tokens.onGradientSecondary)
                HStack(spacing: Space.s4) {
                    // The prototype's hero button: white capsule, dark label (always readable on the gradient).
                    Button(action: start) {
                        Text("Start").font(tokens.bodyStrong)
                            .frame(maxWidth: .infinity, minHeight: tokens.ctaHeight)
                    }
                    .buttonStyle(.glassProminent)
                    .tint(.white)
                    .foregroundStyle(Color(hex: "#0d2330"))
                    .accessibilityLabel("Start \(suggestion.title)")
                    Button(action: next) {
                        Text("Something else").font(tokens.bodyStrong).underline()
                            .frame(minHeight: tokens.tapTarget)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(tokens.onGradient)
                }
            }
            .padding(Space.s4)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(minHeight: 316 * tokens.scale)
        .background(tokens.gradient(for: entry),
                    in: RoundedRectangle(cornerRadius: tokens.cardRadius, style: .continuous))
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

private struct ActivityTile: View {
    let entry: CatalogEntry
    let tokens: Tokens
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack(alignment: .bottomLeading) {
                tokens.gradient(for: entry)
                ActivityFigure(id: entry.figureID)
                    .padding(.horizontal, Space.s3)
                    .padding(.top, Space.s3)
                    .padding(.bottom, Space.s6)
                LinearGradient(colors: [.clear, .black.opacity(0.45)], startPoint: .center, endPoint: .bottom)
                Text(entry.name)
                    .font(tokens.bodyStrong)
                    .foregroundStyle(tokens.onGradient)
                    .padding(Space.s3)
            }
            .aspectRatio(1, contentMode: .fit)
            .clipShape(RoundedRectangle(cornerRadius: tokens.cardRadius, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(entry.name)
        .accessibilityHint(entry.summary)
    }
}
