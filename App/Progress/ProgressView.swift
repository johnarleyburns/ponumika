import SwiftUI
import Charts
import PonumikaCore

/// Progress, as in the prototype's calm design: Today, Week or All, one ring with the
/// total in the middle, and a row for each activity you did. Tap a row for its page.
struct ProgressTab: View {
    let customs: CustomActivityStore
    let history: HistoryStore
    @State private var range: ProgressRange = .week

    /// The prototype's ring colours, by the activity's place in the catalog.
    private static let ring = ["#ff5a36", "#35e4d4", "#ffc247", "#7a8cff", "#e65fd0", "#6fd86a", "#ff8fa3",
                               "#4cc3ff", "#b58cff", "#c9a36b", "#9be15d", "#f07e3a", "#58d5b0", "#d4d4d4"]

    private var earned: Int {
        let records = history.records
        return Set(records.map(\.activityID)).reduce(Awards.overall(records: records).count(where: \.isEarned)) {
            $0 + Awards.ladder(activityID: $1, name: "", records: records).count(where: \.isEarned)
        }
    }

    private func entry(_ id: String) -> CatalogEntry? { ActivityCatalog.entry(id: id) ?? customs.entry(id: id) }

    private func color(_ id: String) -> Color {
        let i = ActivityCatalog.all.firstIndex { $0.id == id } ?? 13
        return Color(hex: Self.ring[i % Self.ring.count])
    }

    var body: some View {
        withTokens { tk in
            let b = ProgressBreakdown(records: history.records, range: range, today: CalendarView.today(),
                                      groupOf: { entry($0)?.group })
            NavigationStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: Space.s4) {
                        Text("Progress").font(tk.title).padding(.top, Space.s4)
                            .accessibilityAddTraits(.isHeader)
                        Picker("Range", selection: $range) {
                            ForEach(ProgressRange.allCases, id: \.self) { Text($0 == .allTime ? "All" : $0.title).tag($0) }
                        }
                        .pickerStyle(.segmented)
                        if let notice = history.notice { CautionLine(text: notice, tokens: tk) }
                        ring(b, tk)
                        if b.activities.isEmpty {
                            Text("Nothing yet").font(tk.body).foregroundStyle(.secondary)
                                .frame(maxWidth: .infinity)
                        } else {
                            rows(b, tk)
                        }
                        VStack(spacing: 0) {
                            NavigationLink { AwardsView(customs: customs, history: history) } label: {
                                ProgressRow(title: "Awards", value: "\(earned)", tokens: tk)
                            }
                            .buttonStyle(.plain)
                            Divider().padding(.leading, Space.s4)
                            NavigationLink { TestsView() } label: { ProgressRow(title: "Tests", value: "", tokens: tk) }
                                .buttonStyle(.plain)
                            Divider().padding(.leading, Space.s4)
                            NavigationLink { ListeningView() } label: { ProgressRow(title: "Listening", value: "", tokens: tk) }
                                .buttonStyle(.plain)
                            Divider().padding(.leading, Space.s4)
                            NavigationLink { DataView(history: history) } label: {
                                ProgressRow(title: "Data", value: "\(history.records.count)", tokens: tk)
                            }
                            .buttonStyle(.plain)
                        }
                        .background(Color(.secondarySystemGroupedBackground),
                                    in: RoundedRectangle(cornerRadius: tk.cardRadius, style: .continuous))
                    }
                    .padding(.horizontal, Space.s5)
                    .padding(.bottom, Space.s6)
                    .frame(maxWidth: tk.contentWidth)
                    .frame(maxWidth: .infinity)
                }
                .background(Color(.systemGroupedBackground).ignoresSafeArea())
            }
        }
    }

    private func ring(_ b: ProgressBreakdown, _ tk: Tokens) -> some View {
        let slices = b.activities.map { ($0.activityID, Double($0.seconds), color($0.activityID)) }
        let shown = slices.isEmpty ? [("none", 1.0, Color(.systemFill))] : slices
        return Chart(shown, id: \.0) { s in
            SectorMark(angle: .value("Time", s.1), innerRadius: .ratio(0.6))
                .foregroundStyle(s.2)
        }
        .frame(width: 168 * tk.scale, height: 168 * tk.scale)
        .overlay { Text(DurationText.short(seconds: b.loggedSeconds)).font(tk.bodyStrong).monospacedDigit() }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Total time")
        .accessibilityValue(DurationText.short(seconds: b.loggedSeconds))
    }

    private func rows(_ b: ProgressBreakdown, _ tk: Tokens) -> some View {
        VStack(spacing: 0) {
            ForEach(b.activities) { row in
                if let e = entry(row.activityID) {
                    NavigationLink { ActivityProgressView(entry: e, history: history) } label: {
                        ProgressRow(entry: e, title: e.name, value: DurationText.short(seconds: row.seconds), tokens: tk)
                    }
                    .buttonStyle(.plain)
                } else {
                    ProgressRow(title: "Removed activity", value: DurationText.short(seconds: row.seconds), link: false, tokens: tk)
                }
                if row.id != b.activities.last?.id { Divider().padding(.leading, Space.s4) }
            }
        }
        .background(Color(.secondarySystemGroupedBackground),
                    in: RoundedRectangle(cornerRadius: tk.cardRadius, style: .continuous))
    }
}

/// A picture, a name, a value and an arrow.
private struct ProgressRow: View {
    var entry: CatalogEntry?
    let title: String
    let value: String
    var link = true
    let tokens: Tokens

    var body: some View {
        HStack(spacing: Space.s3) {
            if let entry { ActivityThumb(entry: entry, tokens: tokens) }
            Text(title).font(tokens.body)
            Spacer()
            Text(value).font(tokens.body).foregroundStyle(.secondary).monospacedDigit()
            if link {
                Image(systemName: "chevron.right").font(tokens.caption).foregroundStyle(.secondary)
                    .accessibilityHidden(true)
            }
        }
        .padding(.horizontal, Space.s4)
        .padding(.vertical, Space.s2)
        .frame(minHeight: tokens.tapTarget)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// One activity: this week, all time, the last seven days, and its sessions.
struct ActivityProgressView: View {
    let entry: CatalogEntry
    let history: HistoryStore

    var body: some View {
        withTokens { tk in
            let stats = ActivityStats(records: history.records, activityID: entry.id, now: Date())
            ScrollView {
                VStack(alignment: .leading, spacing: Space.s4) {
                    FigureCard(entry: entry, title: entry.name, figureWidth: 200, tokens: tk)
                    HStack(spacing: Space.s3) {
                        number(stats.weekSeconds, "This week", tk)
                        number(stats.totalSeconds, "All time", tk)
                    }
                    days(stats, tk)
                    if entry.id == "str" { MuscleWeek(records: history.records, tokens: tk) }
                    if !stats.sessions.isEmpty {
                        Text("SESSIONS").font(tk.captionStrong).foregroundStyle(.secondary)
                            .accessibilityAddTraits(.isHeader)
                        VStack(spacing: 0) {
                            let shown = Array(stats.sessions.prefix(50))
                            ForEach(shown) { r in
                                session(r, tk)
                                if r.id != shown.last?.id { Divider().padding(.leading, Space.s4) }
                            }
                        }
                        .background(Color(.secondarySystemGroupedBackground),
                                    in: RoundedRectangle(cornerRadius: tk.cardRadius, style: .continuous))
                    }
                }
                .padding(.horizontal, Space.s5)
                .padding(.bottom, Space.s6)
                .frame(maxWidth: tk.contentWidth)
                .frame(maxWidth: .infinity)
            }
            .background(Color(.systemGroupedBackground).ignoresSafeArea())
            .navigationTitle(entry.name)
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func number(_ seconds: Int, _ label: String, _ tk: Tokens) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(DurationText.short(seconds: seconds)).font(tk.title).monospacedDigit()
                .lineLimit(1).minimumScaleFactor(0.6)
            Text(label).font(tk.caption).foregroundStyle(.secondary)
        }
        .padding(Space.s4)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground),
                    in: RoundedRectangle(cornerRadius: tk.cardRadius, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    private func days(_ stats: ActivityStats, _ tk: Tokens) -> some View {
        let most = max(1, stats.days.map(\.seconds).max() ?? 1)
        return HStack(alignment: .bottom, spacing: Space.s2) {
            ForEach(stats.days, id: \.date) { d in
                VStack(spacing: Space.s1) {
                    Capsule().fill(tk.accent)
                        .frame(height: max(4, 64 * CGFloat(d.seconds) / CGFloat(most)))
                    Text(d.date, format: .dateTime.weekday(.narrow)).font(tk.caption).foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text(d.date, format: .dateTime.weekday(.wide)))
                .accessibilityValue(DurationText.short(seconds: d.seconds))
            }
        }
    }

    @ViewBuilder private func session(_ r: RunRecord, _ tk: Tokens) -> some View {
        let day = r.startedAt.formatted(.dateTime.weekday().month().day().hour().minute())
        if r.outdoor != nil || r.heart != nil || r.strength != nil {
            NavigationLink { OutdoorDetailView(record: r, name: entry.name) } label: {
                ProgressRow(title: day, value: DurationText.short(seconds: r.seconds), tokens: tk)
            }
            .buttonStyle(.plain)
        } else {
            ProgressRow(title: day, value: DurationText.short(seconds: r.seconds), link: false, tokens: tk)
        }
    }
}
