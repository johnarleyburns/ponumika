import PonumikaCore
import SwiftUI

/// The Watch app's five pages, as in the prototype: Today, Calendar, Activities, Progress
/// and More. Swipe between them; the crown scrolls each one. Nothing touchable sits in
/// the top bar, and a tap on an activity starts it.
struct WatchHome: View {
    let history: HistoryStore
    let sync: PlanSync
    @Binding var page: Int
    let start: (RunPlan) -> Void

    private static let titles = ["Today", "Calendar", "Activities", "Progress", "More"]

    var body: some View {
        withTokens { tk in
            TabView(selection: $page) {
                WatchTodayPage(history: history, sync: sync, tokens: tk, start: start) { page = 1 }.tag(0)
                WatchCalendarPage(sync: sync, tokens: tk, start: start).tag(1)
                WatchActivitiesPage(sync: sync, tokens: tk, start: start).tag(2)
                WatchProgressPage(history: history, sync: sync, tokens: tk).tag(3)
                WatchMorePage(tokens: tk).tag(4)
            }
            .tabViewStyle(.page)
            .navigationTitle(Self.titles[min(max(page, 0), 4)])
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

/// One suggestion, something else, what you did today, what is next.
private struct WatchTodayPage: View {
    let history: HistoryStore
    let sync: PlanSync
    let tokens: Tokens
    let start: (RunPlan) -> Void
    let openCalendar: () -> Void
    @State private var skip = 0

    var body: some View {
        let now = Date()
        let ranked = SuggestionEngine.ranked(now: now, history: history.records)
        let pick = ranked.isEmpty ? nil : ranked[skip % min(ranked.count, 6)]
        let today = history.records.filter { Calendar.current.isDate($0.startedAt, inSameDayAs: now) }
        ScrollView {
            VStack(alignment: .leading, spacing: Space.s2) {
                if let pick, let entry = ActivityCatalog.entry(id: pick.activityID) {
                    hero(entry, pick)
                    if ranked.count > 1 {
                        Button("Something else") { skip += 1 }
                            .font(tokens.bodyStrong).foregroundStyle(tokens.accent)
                            .buttonStyle(.plain)
                            .frame(maxWidth: .infinity, minHeight: tokens.tapTarget)
                    }
                }
                heading("Today so far")
                if today.isEmpty {
                    Text("Nothing yet").font(tokens.caption).foregroundStyle(.secondary)
                }
                ForEach(today) { r in
                    WatchFact(sync.entry(id: r.activityID)?.name ?? "Activity", "\(max(1, r.seconds / 60)) min", tokens)
                }
                if let next = nextEvent(now) {
                    heading("Next up")
                    Button(action: openCalendar) {
                        WatchFact(sync.entry(id: next.activityID)?.name ?? "Activity", next.time, tokens)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, Space.s1)
        }
    }

    private func hero(_ entry: CatalogEntry, _ pick: Suggestion) -> some View {
        VStack(alignment: .leading, spacing: Space.s1) {
            ActivityFigure(id: entry.figureID)
                .frame(maxWidth: .infinity, maxHeight: 62)
            Text(entry.name).font(tokens.title).foregroundStyle(tokens.onGradient)
                .lineLimit(1).minimumScaleFactor(0.7)
                .accessibilityAddTraits(.isHeader)
            if entry.id != "str" {
                Text("\(pick.minutes) min").font(tokens.caption).foregroundStyle(tokens.onGradientSecondary)
            }
            Button { start(RunPlan(entry: entry, minutes: pick.minutes)) } label: {
                Text("Start").font(tokens.bodyStrong)
                    .foregroundStyle(tokens.inkOnWhite(for: entry))
                    .frame(maxWidth: .infinity, minHeight: tokens.ctaHeight)
                    .background(tokens.onGradient, in: RoundedRectangle(cornerRadius: tokens.controlRadius, style: .continuous))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Start \(entry.name)")
        }
        .padding(Space.s2)
        .background(tokens.hero(for: entry), in: RoundedRectangle(cornerRadius: tokens.cardRadius, style: .continuous))
    }

    private func heading(_ text: String) -> some View {
        Text(text).font(tokens.caption).foregroundStyle(.secondary).padding(.top, Space.s1)
            .accessibilityAddTraits(.isHeader)
    }

    private func nextEvent(_ now: Date) -> CalendarEvent? {
        let clock = now.formatted(Date.FormatStyle(locale: Locale(identifier: "en_GB")).hour(.twoDigits(amPM: .omitted)).minute(.twoDigits))
        return CalendarPlan.events(on: WatchDay.today(), in: sync.events).first { $0.time >= clock }
    }
}

enum WatchDay {
    static func today() -> ISODay {
        ISODay(date: Date(), calendar: .current) ?? ISODay(year: 2026, month: 1, day: 1)!
    }

    static func name(_ offset: Int, _ day: ISODay) -> String {
        if offset == 0 { return "Today" }
        if offset == 1 { return "Tomorrow" }
        let parts = DateComponents(year: day.year, month: day.month, day: day.day)
        return Calendar.current.date(from: parts)?.formatted(.dateTime.weekday().month().day()) ?? day.description
    }
}

/// The next two weeks, as set on the iPhone. Tap an event to start it with its length.
private struct WatchCalendarPage: View {
    let sync: PlanSync
    let tokens: Tokens
    let start: (RunPlan) -> Void

    var body: some View {
        let today = WatchDay.today()
        ScrollView {
            VStack(alignment: .leading, spacing: Space.s2) {
                ForEach(0..<14, id: \.self) { offset in
                    let day = today.adding(days: offset)
                    let events = CalendarPlan.events(on: day, in: sync.events)
                    if offset == 0 || !events.isEmpty {
                        Text(WatchDay.name(offset, day)).font(tokens.bodyStrong).accessibilityAddTraits(.isHeader)
                        if events.isEmpty {
                            Text("Nothing planned").font(tokens.caption).foregroundStyle(.secondary)
                        }
                        ForEach(events) { row($0) }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Space.s1)
        }
    }

    private func row(_ e: CalendarEvent) -> some View {
        let entry = sync.entry(id: e.activityID)
        let name = e.title.isEmpty ? (entry?.name ?? "Activity") : e.title
        return Button { if let entry { start(RunPlan(entry: entry, minutes: e.minutes)) } } label: {
            HStack(spacing: Space.s2) {
                Text(e.time).font(tokens.captionStrong).monospacedDigit()
                Capsule().fill(Color(hex: entry?.gradient.top ?? "#2a6f6f")).frame(width: 3, height: 28)
                VStack(alignment: .leading, spacing: 0) {
                    Text(name).font(tokens.body).lineLimit(1)
                    Text("\(e.minutes) min").font(tokens.caption).foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, Space.s2)
            .frame(minHeight: tokens.tapTarget)
            .background(Color.secondary.opacity(0.2),
                        in: RoundedRectangle(cornerRadius: tokens.controlRadius, style: .continuous))
        }
        .buttonStyle(.plain)
        .disabled(entry == nil)
        .accessibilityLabel("Start \(name) at \(e.time)")
    }
}

/// Every activity as a picture tile, in the fixed order.
private struct WatchActivitiesPage: View {
    let sync: PlanSync
    let tokens: Tokens
    let start: (RunPlan) -> Void
    private let columns = [GridItem(.flexible(), spacing: 5), GridItem(.flexible(), spacing: 5)]

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: Space.s2) {
                ForEach(ActivityCatalog.groups) { section in
                    Text(section.group.title).font(tokens.caption).foregroundStyle(.secondary)
                        .accessibilityAddTraits(.isHeader)
                    LazyVGrid(columns: columns, spacing: 5) {
                        ForEach(section.entries) { e in tile(e) { start(RunPlan(entry: e)) } }
                        ForEach(sync.customs.filter { $0.category == section.group }) { a in
                            tile(a.entry) { start(RunPlan(entry: a.entry, minutes: a.minutes, openEnded: a.openEnded)) }
                        }
                    }
                }
            }
            .padding(.horizontal, Space.s1)
        }
    }

    private func tile(_ e: CatalogEntry, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            ZStack(alignment: .bottomLeading) {
                tokens.scene(for: e)
                ActivityFigure(id: e.figureID)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(.bottom, Space.s4)
                LinearGradient(colors: [.clear, .black.opacity(0.72)], startPoint: .center, endPoint: .bottom)
                Text(e.name).font(tokens.captionStrong).foregroundStyle(tokens.onGradient)
                    .lineLimit(1).minimumScaleFactor(0.7)
                    .padding(Space.s2)
            }
            .frame(height: 84)
            .clipShape(RoundedRectangle(cornerRadius: tokens.cardRadius, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(e.name)
    }
}

/// Exercise this week against the WHO range, the last seven days, the last three runs.
private struct WatchProgressPage: View {
    let history: HistoryStore
    let sync: PlanSync
    let tokens: Tokens

    var body: some View {
        let summary = HistorySummary(records: history.records)
        let minutes = summary.weekExerciseMinutes(today: WatchDay.today()) { sync.entry(id: $0)?.group }
        ScrollView {
            VStack(spacing: Space.s2) {
                ZStack {
                    Circle().stroke(Color.secondary.opacity(0.25), lineWidth: 7)
                    Circle().trim(from: 0, to: min(1, CGFloat(minutes) / 150))
                        .stroke(tokens.accent, style: StrokeStyle(lineWidth: 7, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    VStack(spacing: 0) {
                        Text("\(minutes)").font(tokens.clock).monospacedDigit().lineLimit(1).minimumScaleFactor(0.5)
                        Text("of 150 min").font(tokens.caption).foregroundStyle(.secondary)
                    }
                    .padding(Space.s2)
                }
                .frame(width: 104, height: 104)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Exercise this week")
                .accessibilityValue("\(minutes) of 150 minutes")
                Text("This week. WHO: 150 to 300 min").font(tokens.caption).foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                bars(summary)
                ForEach(Array(summary.recent.prefix(3))) { r in
                    WatchFact(sync.entry(id: r.activityID)?.name ?? "Activity", DurationText.short(seconds: r.seconds), tokens)
                }
            }
            .padding(.horizontal, Space.s1)
        }
    }

    private func bars(_ summary: HistorySummary) -> some View {
        let cal = Calendar.current
        let days = (0..<7).reversed().compactMap { cal.date(byAdding: .day, value: -$0, to: cal.startOfDay(for: Date())) }
        let values = days.map { d in summary.records.filter { cal.isDate($0.startedAt, inSameDayAs: d) }.reduce(0) { $0 + $1.seconds } }
        let most = CGFloat(max(1, values.max() ?? 1))
        return HStack(alignment: .bottom, spacing: 5) {
            ForEach(Array(zip(days, values)), id: \.0) { day, seconds in
                VStack(spacing: 2) {
                    Capsule().fill(tokens.accent).frame(height: max(3, 38 * CGFloat(seconds) / most))
                    Text(day, format: .dateTime.weekday(.narrow)).font(tokens.caption).foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .accessibilityHidden(true)
    }
}

/// The few settings that belong on the wrist. The rest is on the iPhone.
private struct WatchMorePage: View {
    let tokens: Tokens
    @AppStorage("run.cartoon") private var cartoon = true

    var body: some View {
        ScrollView {
            VStack(spacing: Space.s2) {
                Toggle("Animated figures", isOn: $cartoon)
                    .font(tokens.body)
                    .padding(.horizontal, Space.s3)
                    .frame(minHeight: tokens.tapTarget)
                    .background(Color.secondary.opacity(0.2),
                                in: RoundedRectangle(cornerRadius: tokens.controlRadius, style: .continuous))
                WatchFact("Max heart rate", "\(WatchWorkout.maxHeartRate)", tokens)
                Text("Schedules, your own activities and other settings come from the iPhone.")
                    .font(tokens.caption).foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, Space.s1)
        }
    }
}
