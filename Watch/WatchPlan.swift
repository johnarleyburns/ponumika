import PonumikaCore
import SwiftUI

/// Planning on the Watch, as in the prototype: schedule, edit or skip an activity, add your
/// own, log one you already did, and a month calendar. Edits go to the iPhone, which keeps
/// the plan. No button sits in the top bar: Back is at the end of each page.
enum WatchPlanPage: Hashable {
    case event(EventDraft)
    case show(CalendarEvent, ISODay)
    case activity(CustomActivity?)
    case mine, pickToLog, month, listen

    private var key: String {
        switch self {
        case .event(let d): "event \(d.original?.id ?? "new")"
        case .show(let e, let day): "show \(e.id) \(day)"
        case .activity(let a): "activity \(a?.id ?? "new")"
        case .mine: "mine"
        case .pickToLog: "log"
        case .month: "month"
        case .listen: "listen"
        }
    }

    static func == (a: Self, b: Self) -> Bool { a.key == b.key }
    func hash(into hasher: inout Hasher) { hasher.combine(key) }

    #if DEBUG
    @MainActor static func shot(_ name: String, _ sync: PlanSync) -> WatchPlanPage? {
        let today = WatchDay.today()
        switch name {
        case "form": return .event(EventDraft(day: today))
        case "show": return sync.events.first.map { .show($0, today) }
        case "activity": return .activity(nil)
        case "mine": return .mine
        case "log": return .pickToLog
        case "month": return .month
        case "listen": return .listen
        default: return nil
        }
    }
    #endif
}

struct WatchPlanDestination: View {
    let page: WatchPlanPage
    let history: HistoryStore
    let sync: PlanSync
    let start: (RunPlan) -> Void
    /// Back to the five pages, at the given one.
    let home: (Int?) -> Void

    var body: some View {
        switch page {
        case .event(let draft): WatchEventForm(draft: draft, sync: sync, home: home)
        case .show(let e, let day): WatchEventPage(eventID: e.id, day: day, history: history, sync: sync, start: start, home: home)
        case .activity(let a): WatchActivityForm(editing: a, sync: sync, home: home)
        case .mine: WatchMine(sync: sync, home: home)
        case .pickToLog: WatchLogPick(history: history, sync: sync, home: home)
        case .month: WatchMonth(history: history, sync: sync, start: start, home: home)
        case .listen: WatchListenPage()
        }
    }
}

// MARK: Pieces

/// A page of rows with Back (or Done) at its end.
struct WatchPlanShell<Content: View>: View {
    let title: String
    var closing = "Back"
    @ViewBuilder let content: (Tokens) -> Content
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        withTokens { tk in
            ScrollView {
                VStack(alignment: .leading, spacing: Space.s2) {
                    content(tk)
                    WatchPill(closing, tk) { dismiss() }
                }
                .padding(.horizontal, Space.s1)
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
        }
    }
}

struct WatchPill: View {
    let title: String
    let tokens: Tokens
    var prominent = false
    var destructive = false
    let action: () -> Void

    init(_ title: String, _ tokens: Tokens, prominent: Bool = false, destructive: Bool = false, action: @escaping () -> Void) {
        self.title = title; self.tokens = tokens; self.prominent = prominent; self.destructive = destructive
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Text(title).font(tokens.bodyStrong).lineLimit(1).minimumScaleFactor(0.7)
                .foregroundStyle(prominent ? AnyShapeStyle(.black) : destructive ? AnyShapeStyle(.red) : AnyShapeStyle(.primary))
                .frame(maxWidth: .infinity, minHeight: tokens.ctaHeight)
                .background(prominent ? tokens.accent : Color.secondary.opacity(0.25), in: Capsule())
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

/// What a row looks like, for buttons and links alike.
struct WatchRowLabel: View {
    let title: String
    var detail: String?
    var entry: CatalogEntry?
    var checked = false
    var chevron = true
    let tokens: Tokens

    var body: some View {
        HStack(spacing: Space.s2) {
            if let entry {
                Circle().fill(tokens.scene(for: entry)).frame(width: Space.s4, height: Space.s4).accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 0) {
                Text(title).font(tokens.body).lineLimit(2).minimumScaleFactor(0.8)
                if let detail { Text(detail).font(tokens.caption).foregroundStyle(.secondary).lineLimit(2) }
            }
            Spacer(minLength: 0)
            if checked {
                Image(systemName: "checkmark").font(tokens.captionStrong).foregroundStyle(tokens.accent).accessibilityLabel("Selected")
            } else if chevron {
                Image(systemName: "chevron.right").font(tokens.caption).foregroundStyle(.secondary).accessibilityHidden(true)
            }
        }
        .padding(.horizontal, Space.s3)
        .padding(.vertical, Space.s1)
        .frame(maxWidth: .infinity, minHeight: tokens.tapTarget)
        .background(Color.secondary.opacity(0.2), in: RoundedRectangle(cornerRadius: tokens.controlRadius, style: .continuous))
        .contentShape(Rectangle())
    }
}

struct WatchRow: View {
    let label: WatchRowLabel
    let action: () -> Void

    init(_ title: String, detail: String? = nil, entry: CatalogEntry? = nil, checked: Bool = false, chevron: Bool = true,
         _ tokens: Tokens, action: @escaping () -> Void) {
        label = WatchRowLabel(title: title, detail: detail, entry: entry, checked: checked, chevron: chevron, tokens: tokens)
        self.action = action
    }

    var body: some View { Button(action: action) { label }.buttonStyle(.plain) }
}

/// A big number of minutes with −5, −, + and +5. The crown turns it too.
private struct WatchMinutes: View {
    @Binding var minutes: Int
    let tokens: Tokens

    var body: some View {
        VStack(spacing: Space.s2) {
            HStack(alignment: .firstTextBaseline, spacing: Space.s1) {
                Text("\(minutes)").font(tokens.clock).monospacedDigit().lineLimit(1).minimumScaleFactor(0.5)
                Text("min").font(tokens.body).foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Length")
            .accessibilityValue("\(minutes) minutes")
            .accessibilityAdjustableAction { set(minutes + ($0 == .increment ? 5 : -5)) }
            HStack(spacing: Space.s1) {
                ForEach([-5, -1, 1, 5], id: \.self) { d in
                    Button { set(minutes + d) } label: {
                        Text(d > 0 ? "+\(d)" : "−\(-d)").font(tokens.bodyStrong)
                            .frame(maxWidth: .infinity, minHeight: tokens.tapTarget)
                            .background(Color.secondary.opacity(0.25),
                                        in: RoundedRectangle(cornerRadius: tokens.controlRadius, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
            .accessibilityHidden(true)
        }
    }

    private func set(_ n: Int) { minutes = min(600, max(1, n)) }
}

// MARK: Events

/// One day's events as rows. What you did already is marked.
struct WatchDayEvents: View {
    let day: ISODay
    let history: HistoryStore
    let sync: PlanSync
    let tokens: Tokens
    let open: (WatchPlanPage) -> Void

    var body: some View {
        let events = CalendarPlan.events(on: day, in: sync.events)
        if events.isEmpty {
            Text("Nothing planned").font(tokens.caption).foregroundStyle(.secondary)
        }
        ForEach(events) { row($0) }
    }

    private func row(_ e: CalendarEvent) -> some View {
        let entry = sync.entry(id: e.activityID)
        let name = WatchEventText.name(e, sync)
        let done = WatchEventText.isDone(e, day, history)
        return Button { open(.show(e, day)) } label: {
            HStack(spacing: Space.s2) {
                Text(e.clockText).font(tokens.captionStrong).monospacedDigit().lineLimit(2).minimumScaleFactor(0.7)
                    .frame(width: 44 * tokens.scale, alignment: .leading)
                Capsule().fill(Color(hex: entry?.gradient.top ?? "#2a6f6f")).frame(width: 3, height: 28)
                VStack(alignment: .leading, spacing: 0) {
                    Text(name).font(tokens.body).lineLimit(1)
                    Text(done ? "\(e.minutes) min · Done" : "\(e.minutes) min").font(tokens.caption).foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, Space.s2)
            .frame(minHeight: tokens.tapTarget)
            .background(Color.secondary.opacity(0.2),
                        in: RoundedRectangle(cornerRadius: tokens.controlRadius, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(name) at \(e.clockText), \(e.minutes) minutes" + (done ? ", done" : ""))
    }
}

@MainActor
enum WatchEventText {
    static func name(_ e: CalendarEvent, _ sync: PlanSync) -> String {
        e.title.isEmpty ? (sync.entry(id: e.activityID)?.name ?? "Activity") : e.title
    }

    static func isDone(_ e: CalendarEvent, _ day: ISODay, _ history: HistoryStore) -> Bool {
        history.records.contains { $0.activityID == e.activityID && ISODay(date: $0.startedAt, calendar: .current) == day }
    }
}

/// One planned activity: Start, Edit, skip the day, delete.
private struct WatchEventPage: View {
    let eventID: String
    let day: ISODay
    let history: HistoryStore
    let sync: PlanSync
    let start: (RunPlan) -> Void
    let home: (Int?) -> Void
    @State private var deleting = false

    var body: some View {
        WatchPlanShell(title: WatchDay.name(day)) { tk in
            if let e = sync.events.first(where: { $0.id == eventID }) {
                page(e, tk)
            } else {
                Text("Removed").font(tk.body).foregroundStyle(.secondary)
            }
        }
    }

    @ViewBuilder private func page(_ e: CalendarEvent, _ tk: Tokens) -> some View {
        let entry = sync.entry(id: e.activityID)
        if let entry {
            VStack(alignment: .leading, spacing: 0) {
                ActivityFigure(id: entry.figureID).frame(maxWidth: .infinity, maxHeight: 56)
                Text(WatchEventText.name(e, sync)).font(tk.title).foregroundStyle(tk.onGradient)
                    .lineLimit(1).minimumScaleFactor(0.7).accessibilityAddTraits(.isHeader)
            }
            .padding(Space.s2)
            .background(tk.hero(for: entry), in: RoundedRectangle(cornerRadius: tk.cardRadius, style: .continuous))
        }
        Text("\(e.clockText) · \(e.minutes) min · \(e.repeatText)").font(tk.caption).foregroundStyle(.secondary)
        if !e.note.isEmpty { Text(e.note).font(tk.caption) }
        if let entry, day == WatchDay.today() {
            WatchPill("Start now", tk, prominent: true) { start(RunPlan(entry: entry, minutes: e.minutes)) }
        }
        NavigationLink {
            WatchEventForm(draft: EventDraft(e, on: day), sync: sync, home: home)
        } label: {
            WatchRowLabel(title: "Edit", tokens: tk)
        }
        .buttonStyle(.plain)
        if e.repeatRule != .once {
            WatchPill("Skip \(WatchDay.name(day))", tk) {
                sync.edit(.skipDay(eventID: e.id, day: day))
                home(1)
            }
        }
        WatchPill(e.repeatRule == .once ? "Delete" : "Delete every day", tk, destructive: true) { deleting = true }
            .confirmationDialog(e.repeatRule == .once ? "Delete this?" : "Delete every day of this?", isPresented: $deleting,
                                titleVisibility: .visible) {
                Button("Delete", role: .destructive) {
                    sync.edit(.deleteEvent(id: e.id))
                    home(1)
                }
                Button("Keep", role: .cancel) {}
            }
    }
}

/// Schedule or edit: activity, time, length, repeat, date, note.
private struct WatchEventForm: View {
    @State var draft: EventDraft
    let sync: PlanSync
    let home: (Int?) -> Void

    var body: some View {
        let entry = sync.entry(id: draft.activityID)
        WatchPlanShell(title: draft.original == nil ? "Schedule" : "Edit") { tk in
            link("Activity", entry?.name ?? "Activity", entry, tk) {
                WatchActivityPick(selected: draft.activityID, sync: sync) { choose($0) }
            }
            link("Starts", CalendarEvent.clockText(hour: draft.hour, minute: draft.minute), nil, tk) {
                WatchTimePick(hour: $draft.hour, minute: $draft.minute)
            }
            link("Length", "\(draft.minutes) min", nil, tk) { WatchLengthPick(minutes: $draft.minutes) }
            repeats(tk)
            if draft.repeatRule == .weekly { weekdays(tk) }
            if draft.repeatRule == .once {
                link("Date", WatchDay.name(draft.date), nil, tk) { WatchDatePick(date: $draft.date) }
            }
            TextField("Note", text: $draft.note).font(tk.body)
            WatchPill("Save", tk, prominent: true, action: save)
                .disabled(!draft.canSave)
                .opacity(draft.canSave ? 1 : 0.5)
            if !draft.canSave { Text("Choose at least one day.").font(tk.caption).foregroundStyle(.secondary) }
        }
    }

    private func link<Page: View>(_ title: String, _ detail: String, _ entry: CatalogEntry?, _ tk: Tokens,
                                  @ViewBuilder to page: @escaping () -> Page) -> some View {
        NavigationLink { page() } label: { WatchRowLabel(title: title, detail: detail, entry: entry, tokens: tk) }
            .buttonStyle(.plain)
    }

    private func repeats(_ tk: Tokens) -> some View {
        HStack(spacing: Space.s1) {
            ForEach([(Repeat.once, "Once"), (.weekly, "Weekly"), (.daily, "Daily")], id: \.0) { rule, name in
                toggle(name, on: draft.repeatRule == rule, tk) { draft.repeatRule = rule }
            }
        }
    }

    private func weekdays(_ tk: Tokens) -> some View {
        // Two lines, so each day is big enough to tap. Monday first.
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Space.s1), count: 4), spacing: Space.s1) {
            ForEach([1, 2, 3, 4, 5, 6, 0], id: \.self) { d in
                toggle(Self.short[d], on: draft.weekdays.contains(d), tk) {
                    if draft.weekdays.contains(d) { draft.weekdays.remove(d) } else { draft.weekdays.insert(d) }
                }
            }
        }
    }

    private static let short = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]

    private func toggle(_ name: String, on: Bool, _ tk: Tokens, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(name).font(on ? tk.captionStrong : tk.caption).lineLimit(1).minimumScaleFactor(0.7)
                .foregroundStyle(on ? AnyShapeStyle(.black) : AnyShapeStyle(.primary))
                .frame(maxWidth: .infinity, minHeight: tk.tapTarget)
                .background(on ? tk.accent : Color.secondary.opacity(0.25),
                            in: RoundedRectangle(cornerRadius: tk.controlRadius, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private func choose(_ id: String) {
        draft.activityID = id
        if draft.original == nil {
            draft.minutes = sync.customs.first { $0.id == id }?.minutes ?? EventDraft.usualMinutes(id)
        }
    }

    private func save() {
        let e = draft.event(newID: "e_" + UUID().uuidString.prefix(8).lowercased(), today: WatchDay.today())
        if e != draft.original { sync.edit(.saveEvent(before: draft.original, after: e)) }
        home(1)
    }
}

/// Every activity in the fixed order; a tap chooses and goes back.
private struct WatchActivityPick: View {
    let selected: String?
    let sync: PlanSync
    let choose: (String) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        WatchPlanShell(title: "Activity") { tk in
            WatchActivityRows(sync: sync, tokens: tk) { e in
                WatchRow(e.name, entry: e, checked: e.id == selected, chevron: false, tk) {
                    choose(e.id)
                    dismiss()
                }
            }
        }
    }
}

private struct WatchActivityRows<Row: View>: View {
    let sync: PlanSync
    let tokens: Tokens
    @ViewBuilder let row: (CatalogEntry) -> Row

    var body: some View {
        ForEach(ActivityCatalog.groups) { section in
            Text(section.group.title).font(tokens.caption).foregroundStyle(.secondary).accessibilityAddTraits(.isHeader)
            ForEach(section.entries) { row($0) }
            ForEach(sync.customs.filter { $0.category == section.group }) { row($0.entry) }
        }
    }
}

/// Two wheels for the crown. The hour names morning or evening where the clock does.
private struct WatchTimePick: View {
    @Binding var hour: Int
    @Binding var minute: Int
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        withTokens { tk in
            VStack(spacing: Space.s2) {
                HStack(spacing: Space.s1) {
                    Picker("Hour", selection: $hour) {
                        ForEach(0..<24, id: \.self) { Text(Self.hourText($0)).font(tk.title).tag($0) }
                    }
                    Picker("Minute", selection: $minute) {
                        ForEach(Array(Set(stride(from: 0, to: 60, by: 5)).union([minute])).sorted(), id: \.self) {
                            Text($0 < 10 ? "0\($0)" : "\($0)").font(tk.title).tag($0)
                        }
                    }
                }
                .pickerStyle(.wheel)
                WatchPill("Done", tk, prominent: true) { dismiss() }
            }
            .padding(.horizontal, Space.s1)
            .navigationTitle("Starts at")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
        }
    }

    private static func hourText(_ h: Int) -> String {
        let parts = DateComponents(year: 2026, month: 1, day: 5, hour: h)
        return Calendar.current.date(from: parts)?.formatted(.dateTime.hour()) ?? "\(h)"
    }
}

private struct WatchLengthPick: View {
    @Binding var minutes: Int

    var body: some View {
        WatchPlanShell(title: "Length", closing: "Done") { WatchMinutes(minutes: $minutes, tokens: $0) }
    }
}

private struct WatchDatePick: View {
    @Binding var date: ISODay

    var body: some View {
        WatchPlanShell(title: "Date", closing: "Done") { tk in
            Text(WatchDay.name(date)).font(tk.title).lineLimit(1).minimumScaleFactor(0.7)
                .frame(maxWidth: .infinity)
            HStack(spacing: Space.s1) {
                ForEach([-7, -1, 1, 7], id: \.self) { d in
                    Button { date = date.adding(days: d) } label: {
                        Text(d > 0 ? "+\(d)" : "−\(-d)").font(tk.bodyStrong)
                            .frame(maxWidth: .infinity, minHeight: tk.tapTarget)
                            .background(Color.secondary.opacity(0.25),
                                        in: RoundedRectangle(cornerRadius: tk.controlRadius, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(abs(d)) \(abs(d) == 1 ? "day" : "days") \(d > 0 ? "later" : "earlier")")
                }
            }
        }
    }
}

// MARK: Your own activities

private struct WatchMine: View {
    let sync: PlanSync
    let home: (Int?) -> Void

    var body: some View {
        WatchPlanShell(title: "My activities") { tk in
            if sync.customs.isEmpty {
                Text("None yet. Add judo, tai chi, a painting class.").font(tk.caption).foregroundStyle(.secondary)
            }
            ForEach(sync.customs) { a in
                let event = sync.events.first { $0.activityID == a.id }
                let length = a.openEnded ? "Open-ended" : "\(a.minutes) min"
                NavigationLink { WatchActivityForm(editing: a, sync: sync, home: home) } label: {
                    WatchRowLabel(title: a.name, detail: event.map { "\(length) · \($0.repeatText) \($0.clockText)" } ?? length,
                                  entry: a.entry, tokens: tk)
                }
                .buttonStyle(.plain)
            }
            NavigationLink { WatchActivityForm(editing: nil, sync: sync, home: home) } label: {
                WatchRowLabel(title: "New activity", tokens: tk)
            }
            .buttonStyle(.plain)
        }
    }
}

/// New activity, or edit one: name, category, looks like, usual length.
private struct WatchActivityForm: View {
    let editing: CustomActivity?
    let sync: PlanSync
    let home: (Int?) -> Void
    @State private var name: String
    @State private var category: ActivityGroup
    @State private var figureID: String
    @State private var minutes: Int
    @State private var openEnded: Bool
    @State private var scheduling: WatchPlanPage?
    @State private var deleting = false

    init(editing: CustomActivity?, sync: PlanSync, home: @escaping (Int?) -> Void) {
        self.editing = editing
        self.sync = sync
        self.home = home
        _name = State(initialValue: editing?.name ?? "")
        _category = State(initialValue: editing?.category ?? .exercise)
        _figureID = State(initialValue: editing?.figureID ?? "yoga")
        _minutes = State(initialValue: editing?.minutes ?? 45)
        _openEnded = State(initialValue: editing?.openEnded ?? false)
    }

    private func made(_ id: String) -> CustomActivity? {
        CustomActivity.make(id: id, name: name, category: category, minutes: minutes, openEnded: openEnded, figureID: figureID)
    }

    var body: some View {
        WatchPlanShell(title: editing == nil ? "New activity" : "Edit") { tk in
            TextField("Name", text: $name).font(tk.body)
            NavigationLink { WatchCategoryPick(category: $category) } label: {
                WatchRowLabel(title: "Category", detail: Self.name(category), tokens: tk)
            }
            .buttonStyle(.plain)
            NavigationLink { WatchLookPick(figureID: $figureID) } label: {
                WatchRowLabel(title: "Looks like", detail: ActivityCatalog.entry(id: figureID)?.name,
                              entry: ActivityCatalog.entry(id: figureID), tokens: tk)
            }
            .buttonStyle(.plain)
            if !openEnded {
                NavigationLink { WatchLengthPick(minutes: $minutes) } label: {
                    WatchRowLabel(title: "Usual length", detail: "\(minutes) min", tokens: tk)
                }
                .buttonStyle(.plain)
            }
            Toggle("Open-ended", isOn: $openEnded).font(tk.body)
                .padding(.horizontal, Space.s3).frame(minHeight: tk.tapTarget)
                .background(Color.secondary.opacity(0.2),
                            in: RoundedRectangle(cornerRadius: tk.controlRadius, style: .continuous))
            let ready = made("check") != nil
            WatchPill("Save", tk, prominent: true) { if save() != nil { home(2) } }.disabled(!ready).opacity(ready ? 1 : 0.5)
            if editing == nil {
                WatchPill("Save and schedule", tk) {
                    if let a = save() { scheduling = .event(EventDraft(day: WatchDay.today(), activityID: a.id, minutes: a.minutes)) }
                }
                .disabled(!ready).opacity(ready ? 1 : 0.5)
            } else {
                WatchPill("Delete", tk, destructive: true) { deleting = true }
                    .confirmationDialog("Delete \(name)? Its planned times go too. What you did stays in Progress.",
                                        isPresented: $deleting, titleVisibility: .visible) {
                        Button("Delete", role: .destructive) {
                            if let editing { sync.edit(.deleteActivity(id: editing.id)) }
                            home(2)
                        }
                        Button("Keep", role: .cancel) {}
                    }
            }
        }
        .navigationDestination(item: $scheduling) { page in
            if case .event(let draft) = page { WatchEventForm(draft: draft, sync: sync, home: home) }
        }
    }

    private func save() -> CustomActivity? {
        guard let a = made(editing?.id ?? "c_" + UUID().uuidString.prefix(8).lowercased()) else { return nil }
        if a != editing { sync.edit(.saveActivity(before: editing, after: a)) }
        return a
    }

    static func name(_ g: ActivityGroup) -> String { g == .onTheGoAndRest ? "Rest" : g.title }
}

private struct WatchCategoryPick: View {
    @Binding var category: ActivityGroup
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        WatchPlanShell(title: "Category") { tk in
            ForEach(ActivityGroup.allCases, id: \.self) { g in
                WatchRow(WatchActivityForm.name(g), checked: g == category, chevron: false, tk) {
                    category = g
                    dismiss()
                }
            }
        }
    }
}

private struct WatchLookPick: View {
    @Binding var figureID: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        WatchPlanShell(title: "Looks like") { tk in
            ForEach(ActivityCatalog.all) { e in
                WatchRow(e.name, entry: e, checked: e.id == figureID, chevron: false, tk) {
                    figureID = e.id
                    dismiss()
                }
            }
        }
    }
}

// MARK: Log

private struct WatchLogPick: View {
    let history: HistoryStore
    let sync: PlanSync
    let home: (Int?) -> Void

    var body: some View {
        WatchPlanShell(title: "Log") { tk in
            WatchActivityRows(sync: sync, tokens: tk) { e in
                NavigationLink { WatchLogPage(entry: e, history: history, home: home) } label: {
                    WatchRowLabel(title: e.name, entry: e, tokens: tk)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

/// Something you just did without the app: how long, and into history.
private struct WatchLogPage: View {
    let entry: CatalogEntry
    let history: HistoryStore
    let home: (Int?) -> Void
    @State private var minutes = 30
    @State private var logged = false

    var body: some View {
        WatchPlanShell(title: entry.name) { tk in
            WatchMinutes(minutes: $minutes, tokens: tk)
            WatchPill("Log it, just finished", tk, prominent: true) {
                guard !logged else { return }
                let r = RunRecord(id: UUID().uuidString, activityID: entry.id,
                                  startedAt: Date().addingTimeInterval(Double(-minutes * 60)), seconds: minutes * 60, completed: true)
                logged = history.add(r)
                if logged { home(0) }
            }
            if let notice = history.notice { Text(notice).font(tk.caption) }
        }
        .sensoryFeedback(.success, trigger: logged)
    }
}

// MARK: Month

private struct WatchMonth: View {
    let history: HistoryStore
    let sync: PlanSync
    let start: (RunPlan) -> Void
    let home: (Int?) -> Void
    /// The first day of the month on screen.
    @State private var month = WatchDay.today().firstOfMonth

    var body: some View {
        WatchPlanShell(title: title) { tk in
            let busy = CalendarPlan.busyDays(year: month.year, month: month.month, in: sync.events)
            let today = WatchDay.today()
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: 7), spacing: Space.s1) {
                ForEach(Array(["M", "T", "W", "T", "F", "S", "S"].enumerated()), id: \.offset) { _, d in
                    Text(d).font(tk.caption).foregroundStyle(.secondary).accessibilityHidden(true)
                }
                ForEach(Array(month.monthGrid.enumerated()), id: \.offset) { _, d in
                    if let d {
                        NavigationLink { WatchDayPage(day: d, history: history, sync: sync, start: start, home: home) } label: {
                            VStack(spacing: 0) {
                                Text("\(d.day)").font(d == today ? tk.captionStrong : tk.caption).monospacedDigit()
                                    .foregroundStyle(d == today ? AnyShapeStyle(tk.accent) : AnyShapeStyle(.primary))
                                Circle().fill(tk.accent).frame(width: Space.s1, height: Space.s1).opacity(busy.contains(d.day) ? 1 : 0)
                            }
                            .frame(maxWidth: .infinity, minHeight: 28)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(WatchDay.name(d) + (busy.contains(d.day) ? ", something planned" : ""))
                    } else {
                        Color.clear.frame(height: 28)
                    }
                }
            }
            HStack(spacing: Space.s2) {
                WatchPill("‹", tk) { month = month.adding(days: -1).firstOfMonth }.accessibilityLabel("Previous month")
                WatchPill("›", tk) { month = month.adding(days: 31).firstOfMonth }.accessibilityLabel("Next month")
            }
        }
    }

    private var title: String {
        let parts = DateComponents(year: month.year, month: month.month, day: 1)
        return Calendar.current.date(from: parts)?.formatted(.dateTime.month().year()) ?? ""
    }
}

private struct WatchDayPage: View {
    let day: ISODay
    let history: HistoryStore
    let sync: PlanSync
    let start: (RunPlan) -> Void
    let home: (Int?) -> Void
    @State private var next: WatchPlanPage?

    var body: some View {
        WatchPlanShell(title: WatchDay.name(day)) { tk in
            WatchDayEvents(day: day, history: history, sync: sync, tokens: tk) { next = $0 }
            WatchPill("Schedule", tk, prominent: true) { next = .event(EventDraft(day: day)) }
        }
        .navigationDestination(item: $next) {
            WatchPlanDestination(page: $0, history: history, sync: sync, start: start, home: home)
        }
    }
}
