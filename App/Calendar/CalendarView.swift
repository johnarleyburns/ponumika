import SwiftUI
import PonumikaCore

/// Calendar: a strip of days, the selected day's events, and one button to add.
struct CalendarView: View {
    let history: HistoryStore
    let customs: CustomActivityStore
    @State private var editing: CalendarEvent?
    @State private var store = CalendarStore.shared
    @State private var deleting: CalendarEvent?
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
                                .frame(width: tk.tapTarget, height: tk.tapTarget)
                                .foregroundStyle(Color(.systemBackground))
                                .background(tk.accent, in: RoundedRectangle(cornerRadius: tk.controlRadius, style: .continuous))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Add an activity")
                    }
                    if todays.isEmpty {
                        VStack(spacing: Space.s2) {
                            if let yoga = ActivityCatalog.entry(id: "yoga") { ActivityThumb(entry: yoga, tokens: tk, size: 120) }
                            Text("Nothing planned").font(tk.body).foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, Space.s5)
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
                AddEventView(day: selected, customs: customs) { store.add($0) }
            }
            .confirmationDialog("Delete every day of this?", isPresented: Binding(get: { deleting != nil }, set: { if !$0 { deleting = nil } }),
                                titleVisibility: .visible, presenting: deleting) { e in
                Button("Delete every day", role: .destructive) { store.removeAll(eventID: e.id) }
            } message: { _ in
                Text("What you already did stays in Progress.")
            }
            .sheet(item: $editing) { e in
                AddEventView(day: selected, customs: customs, existing: e) { store.update($0) }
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
            Text(date.formatted(.dateTime.month(.wide).year())).font(tk.bodyStrong).foregroundStyle(Color.primary)
                .frame(minWidth: 150 * tk.scale)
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
            .foregroundStyle(on ? Color(.systemBackground) : Color.primary)
            .background(on ? tk.accent : Color.clear,
                        in: RoundedRectangle(cornerRadius: tk.controlRadius, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(busy ? "\(d.description), something planned" : d.description)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    /// Tapping an event starts it with the length it was scheduled for.
    private func start(_ e: CalendarEvent) {
        guard let entry = ActivityCatalog.entry(id: e.activityID) ?? customs.entry(id: e.activityID) else { return }
        running = RunPlan(entry: entry, minutes: e.minutes)
    }

    private func row(_ e: CalendarEvent, _ tk: Tokens) -> some View {
        let name = e.title.isEmpty ? (ActivityCatalog.entry(id: e.activityID)?.name ?? customs.entry(id: e.activityID)?.name ?? "Activity") : e.title
        return HStack(spacing: Space.s3) {
            Text(e.clockText).font(tk.captionStrong).monospacedDigit().frame(minWidth: 68 * tk.scale, alignment: .leading)
            VStack(alignment: .leading, spacing: 2) {
                Text(name).font(tk.body)
                Text(e.repeatRule == .once ? "\(e.minutes) min" : "\(e.minutes) min · \(e.repeatText)")
                    .font(tk.caption).foregroundStyle(.secondary)
                if !e.note.isEmpty { Text(e.note).font(tk.caption).foregroundStyle(.secondary) }
            }
            Spacer()
            Button("Start") { start(e) }
                .font(tk.bodyStrong)
                .foregroundStyle(tk.accent)
                .frame(minHeight: tk.tapTarget)
                .accessibilityLabel("Start \(name)")
            Menu {
                Button("Edit") { editing = e }
                if e.repeatRule == .once {
                    Button("Remove", role: .destructive) { store.remove(eventID: e.id, on: selected) }
                } else {
                    Button("Skip this day") { store.remove(eventID: e.id, on: selected) }
                    Button("Delete every day", role: .destructive) { deleting = e }
                }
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
    let customs: CustomActivityStore
    let existing: CalendarEvent?
    let onSave: (CalendarEvent) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var activityID: String
    @State private var time: Date
    @State private var minutes: Int
    @State private var repeatRule: Repeat
    @State private var weekdays: Set<Int>
    @State private var note: String

    init(day: ISODay, customs: CustomActivityStore, existing: CalendarEvent? = nil,
         onSave: @escaping (CalendarEvent) -> Void) {
        self.day = day
        self.customs = customs
        self.existing = existing
        self.onSave = onSave
        let cal = Calendar.current
        let parts = (existing?.time ?? "18:00").split(separator: ":").compactMap { Int($0) }
        let when = cal.date(bySettingHour: parts.first ?? 18, minute: parts.count > 1 ? parts[1] : 0,
                            second: 0, of: Date()) ?? Date()
        _activityID = State(initialValue: existing?.activityID ?? "yoga")
        _time = State(initialValue: when)
        _minutes = State(initialValue: existing?.minutes ?? 30)
        _repeatRule = State(initialValue: existing?.repeatRule ?? .once)
        _weekdays = State(initialValue: Set(existing?.weekdays ?? [day.weekday]))
        _note = State(initialValue: existing?.note ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                Picker("Activity", selection: $activityID) {
                    ForEach(ActivityCatalog.all) { Text($0.name).tag($0.id) }
                    ForEach(customs.items) { Text($0.name).tag($0.id) }
                }
                DatePicker("Time", selection: $time, displayedComponents: .hourAndMinute)
                Picker("Length", selection: $minutes) {
                    ForEach(Array(Set([15, 30, 45, 60, minutes])).sorted(), id: \.self) { Text("\($0) min").tag($0) }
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
                TextField("Note", text: $note)
            }
            .navigationTitle(existing == nil ? "Add" : "Edit")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save).disabled(repeatRule == .weekly && weekdays.isEmpty)
                }
            }
        }
    }

    private func save() {
        let c = Calendar.current.dateComponents([.hour, .minute], from: time)
        let stamp = String(format: "%02d:%02d", c.hour ?? 18, c.minute ?? 0)
        let id = existing?.id ?? "e_" + UUID().uuidString.prefix(8).lowercased()
        var e = CalendarEvent(id: id, activityID: activityID,
                              time: stamp, minutes: minutes, repeatRule: repeatRule,
                              date: repeatRule == .once ? (existing?.date ?? day) : nil,
                              weekdays: repeatRule == .weekly ? weekdays.sorted() : [],
                              from: repeatRule == .once ? nil : (existing?.from ?? day))
        e.note = String(note.trimmingCharacters(in: .whitespacesAndNewlines).prefix(EventDraft.maxNoteLength))
        if let existing {
            e.title = existing.activityID == activityID ? existing.title : ""
            e.skipped = existing.skipped
        }
        onSave(e)
        dismiss()
    }
}
