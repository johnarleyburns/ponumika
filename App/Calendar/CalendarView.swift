import SwiftUI
import PonumikaCore

/// Calendar: a strip of days, the selected day's events, and one button to add.
struct CalendarView: View {
    let history: HistoryStore
    @State private var store = CalendarStore()
    @State private var selected = CalendarView.today()
    @State private var adding = false
    @State private var running: RunPlan?

    static func today() -> ISODay {
        let c = Calendar.current.dateComponents([.year, .month, .day], from: Date())
        return ISODay(year: c.year ?? 2026, month: c.month ?? 1, day: c.day ?? 1) ?? ISODay(year: 2026, month: 1, day: 1)!
    }

    /// The first day of the month on screen.
    @State private var month = CalendarView.firstOfMonth(CalendarView.today())

    private static func firstOfMonth(_ d: ISODay) -> ISODay { ISODay(year: d.year, month: d.month, day: 1) ?? d }

    private var monthDays: [ISODay?] {
        let first = month
        let cal = Calendar.current
        let start = cal.date(from: DateComponents(year: first.year, month: first.month, day: 1)) ?? Date()
        let count = cal.range(of: .day, in: .month, for: start)?.count ?? 30
        // Weeks start on Monday, as in the prototype: Sunday is index 0 in ISODay.weekday.
        let lead = (first.weekday + 6) % 7
        return Array(repeating: nil, count: lead) + (1...count).compactMap { ISODay(year: first.year, month: first.month, day: $0) }
    }

    private func shift(_ delta: Int) {
        let cal = Calendar.current
        guard let start = cal.date(from: DateComponents(year: month.year, month: month.month, day: 1)),
              let moved = cal.date(byAdding: .month, value: delta, to: start) else { return }
        let c = cal.dateComponents([.year, .month], from: moved)
        month = ISODay(year: c.year ?? month.year, month: c.month ?? month.month, day: 1) ?? month
    }

    var body: some View {
        withTokens { tk in
            let todays = CalendarPlan.events(on: selected, in: store.events)
            ScrollView {
                VStack(alignment: .leading, spacing: Space.s4) {
                    Text("Calendar").font(tk.title).accessibilityAddTraits(.isHeader)
                    monthHeader(tk)
                    grid(tk)
                    if let notice = store.recoveredNotice { CautionLine(text: notice, tokens: tk) }
                    HStack {
                        Text(selectedTitle).font(tk.captionStrong).foregroundStyle(.secondary)
                            .textCase(.uppercase).accessibilityAddTraits(.isHeader)
                        Spacer()
                        Button { adding = true } label: {
                            Image(systemName: "plus").font(tk.bodyStrong)
                                .frame(width: tk.ctaHeight, height: tk.ctaHeight)
                        }
                        .buttonStyle(.glassProminent)
                        .tint(tk.accent)
                        .accessibilityLabel("Add an activity")
                    }
                    if todays.isEmpty {
                        Text("Nothing planned.").font(tk.body).foregroundStyle(.secondary)
                    } else {
                        VStack(spacing: 0) {
                            ForEach(Array(todays.enumerated()), id: \.element.id) { i, e in
                                if i > 0 { Divider() }
                                row(e, tk)
                            }
                        }
                        .background(Color(.secondarySystemGroupedBackground),
                                    in: RoundedRectangle(cornerRadius: tk.cardRadius, style: .continuous))
                    }
                }
                .padding(.horizontal, Space.s4)
                .padding(.top, Space.s3)
                .frame(maxWidth: tk.contentWidth)
                .frame(maxWidth: .infinity)
            }
            .background(Color(.systemGroupedBackground).ignoresSafeArea())
            .fullScreenCover(item: $running) { RunDestination(plan: $0, history: history, skipSetup: true) }
            .sheet(isPresented: $adding) {
                AddEventView(day: selected) { store.add($0) }
            }
        }
    }

    private var selectedTitle: String {
        let cal = Calendar.current
        let date = cal.date(from: DateComponents(year: selected.year, month: selected.month, day: selected.day)) ?? Date()
        return date.formatted(.dateTime.weekday(.wide).month(.wide).day())
    }

    private func monthHeader(_ tk: Tokens) -> some View {
        let cal = Calendar.current
        let date = cal.date(from: DateComponents(year: month.year, month: month.month, day: 1)) ?? Date()
        return HStack {
            Button { shift(-1) } label: { Image(systemName: "chevron.left").frame(minWidth: tk.tapTarget, minHeight: tk.tapTarget) }
                .accessibilityLabel("Previous month")
            Text(date.formatted(.dateTime.month(.wide).year())).font(tk.bodyStrong)
            Button { shift(1) } label: { Image(systemName: "chevron.right").frame(minWidth: tk.tapTarget, minHeight: tk.tapTarget) }
                .accessibilityLabel("Next month")
            Spacer()
            Button("Today") {
                selected = CalendarView.today()
                month = CalendarView.firstOfMonth(selected)
            }
            .font(tk.bodyStrong)
            .frame(minHeight: tk.tapTarget)
        }
        .foregroundStyle(tk.accent)
    }

    private func grid(_ tk: Tokens) -> some View {
        let cols = Array(repeating: GridItem(.flexible(), spacing: 0), count: 7)
        return LazyVGrid(columns: cols, spacing: Space.s1) {
            ForEach(Array(["M", "T", "W", "T", "F", "S", "S"].enumerated()), id: \.offset) { _, d in
                Text(d).font(tk.captionStrong).foregroundStyle(.secondary).accessibilityHidden(true)
            }
            ForEach(Array(monthDays.enumerated()), id: \.offset) { _, d in
                if let d { dayCell(d, tk) } else { Color.clear.frame(height: tk.tapTarget) }
            }
        }
    }

    private func dayCell(_ d: ISODay, _ tk: Tokens) -> some View {
        let on = d == selected
        let busy = store.events.contains { $0.occurs(on: d) }
        return Button { selected = d } label: {
            VStack(spacing: 2) {
                Text("\(d.day)").font(tk.body)
                Circle().frame(width: Space.s1, height: Space.s1).opacity(busy ? 1 : 0).accessibilityHidden(true)
            }
            .frame(maxWidth: .infinity, minHeight: tk.tapTarget + Space.s1)
            .foregroundStyle(on ? Color.white : Color.primary)
            .background(on ? tk.accent : Color.clear,
                        in: RoundedRectangle(cornerRadius: tk.controlRadius, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(busy ? "\(d.description), something planned" : d.description)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    /// Tapping an event starts it with the length it was scheduled for.
    private func start(_ e: CalendarEvent) {
        guard let entry = ActivityCatalog.entry(id: e.activityID) else { return }
        running = RunPlan(entry: entry, minutes: e.minutes)
    }

    private func row(_ e: CalendarEvent, _ tk: Tokens) -> some View {
        let name = e.title.isEmpty ? (ActivityCatalog.entry(id: e.activityID)?.name ?? e.activityID) : e.title
        return HStack(spacing: Space.s3) {
            Text(e.time).font(tk.captionStrong).monospacedDigit().frame(minWidth: 52 * tk.scale, alignment: .leading)
            VStack(alignment: .leading, spacing: 2) {
                Text(name).font(tk.body)
                Text("\(e.minutes) min").font(tk.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Button("Start") { start(e) }
                .font(tk.bodyStrong)
                .foregroundStyle(tk.accent)
                .frame(minHeight: tk.tapTarget)
                .accessibilityLabel("Start \(name)")
            Menu {
                Button("Remove", role: .destructive) { store.remove(eventID: e.id, on: selected) }
            } label: {
                Image(systemName: "ellipsis").frame(minWidth: tk.tapTarget, minHeight: tk.tapTarget)
            }
            .accessibilityLabel("More for \(name)")
        }
        .padding(.horizontal, Space.s4)
        .frame(minHeight: tk.ctaHeight)
    }
}

/// New event: activity, time, length, repeat. Nothing else.
struct AddEventView: View {
    let day: ISODay
    let onSave: (CalendarEvent) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var activityID = "yoga"
    @State private var time = Calendar.current.date(bySettingHour: 18, minute: 0, second: 0, of: Date()) ?? Date()
    @State private var minutes = 30
    @State private var repeatRule: Repeat = .once
    @State private var weekdays: Set<Int> = []

    var body: some View {
        NavigationStack {
            Form {
                Picker("Activity", selection: $activityID) {
                    ForEach(ActivityCatalog.all) { Text($0.name).tag($0.id) }
                }
                DatePicker("Time", selection: $time, displayedComponents: .hourAndMinute)
                Picker("Length", selection: $minutes) {
                    ForEach([15, 30, 45, 60], id: \.self) { Text("\($0) min").tag($0) }
                }
                Picker("Repeat", selection: $repeatRule) {
                    Text("Once").tag(Repeat.once)
                    Text("Daily").tag(Repeat.daily)
                    Text("Weekly").tag(Repeat.weekly)
                }
                if repeatRule == .weekly {
                    HStack {
                        ForEach(0..<7, id: \.self) { i in
                            Toggle(["S", "M", "T", "W", "T", "F", "S"][i], isOn: Binding(
                                get: { weekdays.contains(i) },
                                set: { if $0 { weekdays.insert(i) } else { weekdays.remove(i) } }))
                                .toggleStyle(.button)
                        }
                    }
                }
            }
            .navigationTitle("Add")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save).disabled(repeatRule == .weekly && weekdays.isEmpty)
                }
            }
        }
        .onAppear { weekdays = [day.weekday] }
    }

    private func save() {
        let c = Calendar.current.dateComponents([.hour, .minute], from: time)
        let stamp = String(format: "%02d:%02d", c.hour ?? 18, c.minute ?? 0)
        onSave(CalendarEvent(id: "e_" + UUID().uuidString.prefix(8).lowercased(), activityID: activityID,
                             time: stamp, minutes: minutes, repeatRule: repeatRule,
                             date: repeatRule == .once ? day : nil,
                             weekdays: repeatRule == .weekly ? weekdays.sorted() : [],
                             from: repeatRule == .once ? nil : day))
        dismiss()
    }
}
