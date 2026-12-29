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

    private var days: [ISODay] { (-3...10).map { CalendarView.today().adding(days: $0) } }

    var body: some View {
        withTokens { tk in
            VStack(spacing: Space.s3) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: Space.s2) {
                        ForEach(days, id: \.self) { d in
                            dayChip(d, tk)
                        }
                    }
                    .padding(.horizontal, Space.s4)
                }
                if let notice = store.recoveredNotice {
                    Text(notice).font(tk.caption).foregroundStyle(.orange).padding(.horizontal, Space.s4)
                }
                let todays = CalendarPlan.events(on: selected, in: store.events)
                if todays.isEmpty {
                    Spacer()
                    Text("Nothing planned.").font(tk.body).foregroundStyle(.secondary)
                    Spacer()
                } else {
                    List {
                        ForEach(todays) { e in
                            Button { start(e) } label: { row(e, tk) }
                                .buttonStyle(.plain)
                                .swipeActions {
                                    Button("Remove", role: .destructive) { store.remove(eventID: e.id, on: selected) }
                                }
                        }
                    }
                    .listStyle(.plain)
                }
                Button { adding = true } label: {
                    Text("Add")
                        .font(tk.bodyStrong)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: tk.ctaHeight)
                        .background(Color.green, in: Capsule())
                }
                .buttonStyle(.plain)
                .padding(.horizontal, Space.s4)
                .padding(.bottom, Space.s3)
            }
            .padding(.top, Space.s3)
            .frame(maxWidth: tk.contentWidth)
            .frame(maxWidth: .infinity)
            .fullScreenCover(item: $running) { RunDestination(plan: $0, history: history, skipSetup: true) }
            .sheet(isPresented: $adding) {
                AddEventView(day: selected) { store.add($0) }
            }
        }
    }

    /// Tapping an event starts it with the length it was scheduled for.
    private func start(_ e: CalendarEvent) {
        guard let entry = ActivityCatalog.entry(id: e.activityID) else { return }
        running = RunPlan(entry: entry, minutes: e.minutes)
    }

    private func dayChip(_ d: ISODay, _ tk: Tokens) -> some View {
        let on = d == selected
        let busy = store.events.contains { $0.occurs(on: d) }
        return Button { selected = d } label: {
            VStack(spacing: Space.s1) {
                Text(["S", "M", "T", "W", "T", "F", "S"][d.weekday]).font(tk.caption)
                Text("\(d.day)").font(tk.bodyStrong)
                Circle().frame(width: Space.s1 + 2, height: Space.s1 + 2).opacity(busy ? 1 : 0)
            }
            .foregroundStyle(on ? Color.black : Color.primary)
            .frame(width: tk.ctaHeight - Space.s2, height: tk.ctaHeight + Space.s4)
            .background(on ? Color.white : Color.secondary.opacity(0.15), in: Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(d.description)
    }

    private func row(_ e: CalendarEvent, _ tk: Tokens) -> some View {
        let name = e.title.isEmpty ? (ActivityCatalog.entry(id: e.activityID)?.name ?? e.activityID) : e.title
        return HStack {
            Text(e.time).font(tk.bodyStrong).monospacedDigit()
            Text(name).font(tk.body)
            Spacer()
            Text("\(e.minutes) min").font(tk.caption).foregroundStyle(.secondary)
        }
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
