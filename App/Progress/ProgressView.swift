import SwiftUI
import Charts
import PonumikaCore

/// Progress, as in the prototype: Today / Week / All time, a donut of where the time went
/// (with the waking time you did not log as "Uncategorized"), and every activity with its sessions.
struct ProgressTab: View {
    let customs: CustomActivityStore
    let history: HistoryStore
    @State private var range: ProgressRange = .week
    @AppStorage("progress.wakingHours") private var waking = 16

    private func group(of id: String) -> ActivityGroup? {
        ActivityCatalog.entry(id: id)?.group ?? customs.custom(id: id)?.category
    }

    private func name(of id: String) -> String {
        ActivityCatalog.entry(id: id)?.name ?? customs.custom(id: id)?.name ?? "Activity"
    }

    private func color(_ g: ActivityGroup, _ tk: Tokens) -> Color {
        switch g {
        case .exercise: tk.accent
        case .home: tk.good
        case .focus: tk.caution
        case .onTheGoAndRest: Color(hex: "#7a6bd6")
        }
    }

    var body: some View {
        withTokens { tk in
            let b = ProgressBreakdown(records: history.records, range: range, today: CalendarView.today(),
                                      groupOf: group(of:))
            NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Space.s4) {
                    Text("Progress").font(tk.title).padding(.top, Space.s4)
                        .accessibilityAddTraits(.isHeader)
                    Picker("Range", selection: $range) {
                        ForEach(ProgressRange.allCases, id: \.self) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    if let notice = history.notice { CautionLine(text: notice, tokens: tk) }
                    if b.loggedSeconds == 0 {
                        Text("No sessions yet. Finish one and it shows up here.")
                            .font(tk.caption).foregroundStyle(.secondary)
                    }
                    donutCard(b, tk)
                    OutdoorList(records: history.records, name: name(of:), tokens: tk)
                    Text("ACTIVITIES").font(tk.captionStrong).foregroundStyle(.secondary)
                    VStack(spacing: 0) {
                        let rows = Dictionary(uniqueKeysWithValues: b.activities.map { ($0.activityID, $0) })
                        let all = ActivityCatalog.all + customs.items.map(\.entry)
                        ForEach(Array(all.enumerated()), id: \.element.id) { i, e in
                            activityRow(e, rows[e.id], tk)
                            if i < all.count - 1 { Divider().padding(.leading, Space.s6 + Space.s4) }
                        }
                    }
                    .background(Color(.secondarySystemGroupedBackground),
                                in: RoundedRectangle(cornerRadius: tk.cardRadius, style: .continuous))
                }
                .padding(.horizontal, Space.s4)
                .padding(.bottom, Space.s6)
                .frame(maxWidth: tk.contentWidth)
                .frame(maxWidth: .infinity)
            }
            .background(Color(.systemGroupedBackground).ignoresSafeArea())
            }
        }
    }

    private func donutCard(_ b: ProgressBreakdown, _ tk: Tokens) -> some View {
        let uncat = b.uncategorizedSeconds(wakingHoursPerDay: waking)
        let total = max(1, b.loggedSeconds + uncat)
        let slices: [(String, Color, Int)] = ActivityGroup.allCases.compactMap { g in
            guard let s = b.groupSeconds[g], s > 0 else { return nil }
            return (g.title, color(g, tk), s)
        } + [("Uncategorized", Color.secondary, uncat)]
        return VStack(alignment: .leading, spacing: Space.s3) {
            Chart(slices, id: \.0) { s in
                SectorMark(angle: .value("Seconds", s.2), innerRadius: .ratio(0.62), angularInset: 1)
                    .foregroundStyle(s.1)
            }
            .frame(height: 220 * tk.scale)
            .overlay {
                VStack {
                    Text("\(b.loggedSeconds / 60) min").font(tk.bodyStrong).monospacedDigit()
                    Text("logged").font(tk.caption).foregroundStyle(.secondary)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(b.loggedSeconds / 60) minutes logged")
            ForEach(slices, id: \.0) { s in
                HStack {
                    Circle().fill(s.1).frame(width: Space.s3, height: Space.s3)
                    Text(s.0).font(tk.body)
                    Spacer()
                    Text(hours(s.2)).font(tk.bodyStrong).monospacedDigit()
                    Text("\(s.2 * 100 / total)%").font(tk.caption).foregroundStyle(.secondary)
                }
            }
            Divider()
            Stepper(value: $waking, in: 8...20) {
                Text("Waking hours per day: \(waking)").font(tk.caption).foregroundStyle(.secondary)
            }
            Text("Uncategorized is waking time you did not log with the app.")
                .font(tk.caption).foregroundStyle(.secondary)
        }
        .padding(Space.s4)
        .background(Color(.secondarySystemGroupedBackground),
                    in: RoundedRectangle(cornerRadius: tk.cardRadius, style: .continuous))
    }

    private func hours(_ seconds: Int) -> String {
        seconds >= 3600 ? "\(seconds / 3600) h" : "\(seconds / 60) min"
    }

    private func activityRow(_ e: CatalogEntry, _ r: ProgressBreakdown.ActivityRow?, _ tk: Tokens) -> some View {
        HStack(spacing: Space.s3) {
            ActivityFigure(id: e.figureID)
                .frame(width: Space.s6, height: Space.s6)
                .background(tk.gradient(for: e), in: RoundedRectangle(cornerRadius: tk.controlRadius, style: .continuous))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 0) {
                Text(e.name).font(tk.body)
                Text(r.map { "\($0.sessions) session\($0.sessions == 1 ? "" : "s"), \($0.seconds / 60) min" } ?? "No sessions yet")
                    .font(tk.caption).foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(.horizontal, Space.s4)
        .padding(.vertical, Space.s2)
        .accessibilityElement(children: .combine)
    }
}
