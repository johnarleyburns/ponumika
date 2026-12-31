import SwiftUI
import PonumikaCore

/// Today's plan, as set on the iPhone. Tap an event to start it with its length.
/// Back sits at the end of the content (Watch rule), not in the top bar.
struct WatchCalendarView: View {
    let sync: PlanSync
    let start: (RunPlan) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        withTokens { tk in
            let day = Self.today()
            let todays = CalendarPlan.events(on: day, in: sync.events)
            ScrollView {
                VStack(alignment: .leading, spacing: Space.s2) {
                    Text("Today").font(tk.title).accessibilityAddTraits(.isHeader)
                    if todays.isEmpty {
                        Text("Nothing planned. Add events on your iPhone.")
                            .font(tk.caption).foregroundStyle(.secondary)
                    }
                    ForEach(todays) { e in
                        let entry = sync.entry(id: e.activityID)
                        Button {
                            if let entry { start(RunPlan(entry: entry, minutes: e.minutes)) }
                        } label: {
                            HStack {
                                Text(e.time).font(tk.captionStrong).monospacedDigit()
                                VStack(alignment: .leading, spacing: 0) {
                                    Text(e.title.isEmpty ? (entry?.name ?? "Activity") : e.title).font(tk.body)
                                    Text("\(e.minutes) min").font(tk.caption).foregroundStyle(.secondary)
                                }
                                Spacer(minLength: 0)
                            }
                            .frame(minHeight: tk.tapTarget)
                        }
                        .disabled(entry == nil)
                        .accessibilityLabel("Start \(entry?.name ?? "activity") at \(e.time)")
                    }
                    Button("Back") { dismiss() }
                        .font(tk.body)
                        .frame(maxWidth: .infinity, minHeight: tk.tapTarget)
                        .padding(.top, Space.s2)
                }
                .padding(.horizontal, Space.s2)
            }
            .navigationBarBackButtonHidden(true)
        }
    }

    private static func today() -> ISODay {
        let c = Calendar.current.dateComponents([.year, .month, .day], from: Date())
        return ISODay(year: c.year ?? 2026, month: c.month ?? 1, day: c.day ?? 1) ?? ISODay(year: 2026, month: 1, day: 1)!
    }
}
