import SwiftUI
import PonumikaCore

/// Progress: this week, the streak, and the latest runs.
struct ProgressTab: View {
    let customs: CustomActivityStore
    let history: HistoryStore

    var body: some View {
        withTokens { tk in
            let summary = HistorySummary(records: history.records)
            let today = CalendarView.today()
            ScrollView {
                VStack(alignment: .leading, spacing: Space.s4) {
                    Text("Progress").font(tk.title).padding(.top, Space.s4)
                        .accessibilityAddTraits(.isHeader)
                    HStack(spacing: Space.s3) {
                        stat("\(summary.weekMinutes(today: today))", "min this week", tk)
                        stat("\(summary.streak(today: today))", "day streak", tk)
                    }
                    if let notice = history.notice {
                        CautionLine(text: notice, tokens: tk)
                    }
                    if summary.records.isEmpty {
                        Text("Finish an activity and it shows up here.")
                            .font(tk.body).foregroundStyle(.secondary)
                    } else {
                        ForEach(summary.recent.prefix(50)) { r in
                            HStack {
                                Text(ActivityCatalog.entry(id: r.activityID)?.name ?? customs.entry(id: r.activityID)?.name ?? "Activity").font(tk.bodyStrong)
                                Spacer()
                                Text("\(r.seconds / 60) min").font(tk.body).monospacedDigit()
                                Text(r.startedAt, format: .dateTime.month(.abbreviated).day())
                                    .font(tk.caption).foregroundStyle(.secondary)
                            }
                        }
                    }
                }
                .padding(.horizontal, Space.s4)
                .padding(.bottom, Space.s6)
                .frame(maxWidth: tk.contentWidth)
                .frame(maxWidth: .infinity)
            }
        }
    }

    private func stat(_ value: String, _ label: String, _ tk: Tokens) -> some View {
        VStack(alignment: .leading, spacing: Space.s1) {
            Text(value).font(tk.title).monospacedDigit()
            Text(label).font(tk.caption).foregroundStyle(.secondary)
        }
        .padding(Space.s4)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.secondary.opacity(0.15), in: RoundedRectangle(cornerRadius: tk.cardRadius, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}
