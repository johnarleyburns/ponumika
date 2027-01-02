import Observation
import PonumikaCore
import SwiftUI

/// Awards: a figure and a row of dots per activity, as in the prototype, and what is next.
struct AwardsView: View {
    let customs: CustomActivityStore
    let history: HistoryStore

    var body: some View {
        withTokens { tk in
            let records = history.records
            let done = Set(records.map(\.activityID))
            let entries = (ActivityCatalog.all + customs.items.map(\.entry)).filter { done.contains($0.id) }
            List {
                Section { row(nil, "Overall", Awards.overall(records: records), tk) }
                Section {
                    ForEach(entries) { e in row(e, e.name, Awards.ladder(activityID: e.id, name: e.name, records: records), tk) }
                } footer: {
                    Text(entries.isEmpty ? "Finish an activity to earn the first one." : "Each activity has ten: 1, 5, 10, 25 and 50 sessions, and as many hours.")
                }
            }
            .navigationTitle("Awards")
        }
    }

    private func row(_ entry: CatalogEntry?, _ title: String, _ list: [Award], _ tk: Tokens) -> some View {
        let next = Awards.next(list)
        let earned = list.count(where: \.isEarned)
        return HStack(spacing: Space.s3) {
            if let entry { ActivityThumb(entry: entry, tokens: tk) }
            VStack(alignment: .leading, spacing: Space.s1) {
                Text(title).font(tk.body)
                HStack(spacing: Space.s1) {
                    ForEach(list) { a in
                        Circle().fill(a.isEarned ? tk.accent : Color.secondary.opacity(0.25)).frame(width: Space.s2, height: Space.s2)
                    }
                }
                Text(next.map { "Next: \($0.title), \(Int($0.progress * 100))%" } ?? "All earned").font(tk.caption).foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue("\(earned) of \(list.count) earned. " + (next.map { "Next: \($0.title)" } ?? ""))
    }
}

/// Counts listening while something plays, ten seconds at a time.
@MainActor @Observable
final class ListeningMeter {
    static let shared = ListeningMeter()
    private(set) var log = ListeningLog()
    @ObservationIgnored private let url: URL
    @ObservationIgnored private var canWrite = true
    @ObservationIgnored private var counter: Task<Void, Never>?

    private init() {
        let dir = (try? FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                                appropriateFor: nil, create: true)) ?? FileManager.default.temporaryDirectory
        url = dir.appendingPathComponent("listening.json")
        guard let data = try? Data(contentsOf: url) else { return }
        if let loaded = try? JSONDecoder().decode(ListeningLog.self, from: data) { log = loaded }
        else { canWrite = (try? FileManager.default.moveItem(at: url, to: dir.appendingPathComponent("listening.unreadable-\(Int(Date().timeIntervalSince1970)).json"))) != nil }
    }

    func start() {
        guard counter == nil else { return }
        counter = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(10))
                self?.count()
            }
        }
    }

    private var playing: ListeningLog.Kind? {
        if BookReader.shared.isReading { return .read }
        if BookPlayer.shared.isPlaying { return BookPlayer.shared.current?.book.kind == .podcast ? .podcast : .book }
        if MusicPlayer.shared.isPlaying { return .music }
        if RadioPlayer.shared.isLive { return .radio }
        return AppleMusic.shared.isPlaying ? .apple : nil
    }

    private func count() {
        guard let kind = playing, let today = ISODay(date: Date(), calendar: .current) else { return }
        log.add(10, of: kind, on: today)
        if canWrite { try? JSONEncoder().encode(log).write(to: url, options: .atomic) }
    }
}

struct ListeningView: View {
    @State private var meter = ListeningMeter.shared

    var body: some View {
        withTokens { tk in
            let today = CalendarView.today()
            let days = (0..<7).reversed().map { today.adding(days: -$0) }
            let values = days.map { meter.log.seconds(on: $0) }
            let top = max(60, values.max() ?? 0)
            let week = meter.log.week(ending: today)
            List {
                Section {
                    HStack(alignment: .bottom, spacing: Space.s2) {
                        ForEach(Array(zip(days, values)), id: \.0) { day, value in
                            VStack(spacing: Space.s1) {
                                RoundedRectangle(cornerRadius: Space.s1, style: .continuous)
                                    .fill(value > 0 ? tk.accent : Color.secondary.opacity(0.25))
                                    .frame(height: max(4, 70 * CGFloat(value) / CGFloat(top)))
                                Text(Self.letter(day)).font(tk.caption).foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity)
                            .accessibilityElement(children: .ignore)
                            .accessibilityLabel(day.description)
                            .accessibilityValue(DurationText.short(seconds: value))
                        }
                    }
                    .frame(height: 100, alignment: .bottom)
                    LabeledContent("This week", value: DurationText.short(seconds: values.reduce(0, +)))
                }
                if week.isEmpty {
                    Section { Text("Listening time appears here as you play music, books or podcasts.").foregroundStyle(.secondary) }
                } else {
                    Section {
                        ForEach(week, id: \.kind) { LabeledContent($0.kind.title, value: DurationText.short(seconds: $0.seconds)) }
                    } header: {
                        Text("By kind")
                    } footer: {
                        Text("Counted on this iPhone only. What you hear on the Watch without it is not included.")
                    }
                }
            }
            .font(tk.body)
            .navigationTitle("Listening")
        }
    }

    private static func letter(_ d: ISODay) -> String {
        let names = Calendar.current.veryShortWeekdaySymbols
        let date = Calendar.current.date(from: DateComponents(year: d.year, month: d.month, day: d.day)) ?? Date()
        return names[Calendar.current.component(.weekday, from: date) - 1]
    }
}
