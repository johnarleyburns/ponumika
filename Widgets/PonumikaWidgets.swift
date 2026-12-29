import SwiftUI
import WidgetKit
import PonumikaCore

/// One widget for the phone Home and Lock Screen and for Watch complications:
/// what is next on the schedule, and this week's active minutes. It reads the
/// snapshot the app writes into the shared App Group folder and shows nothing
/// else; there is no network and no tracking.
struct SnapshotEntry: TimelineEntry {
    let date: Date
    let snapshot: WidgetSnapshot
}

struct SnapshotProvider: TimelineProvider {
    private func current(_ now: Date) -> WidgetSnapshot {
        guard let url = FileManager.default
            .containerURL(forSecurityApplicationGroupIdentifier: WidgetSnapshot.appGroup)?
            .appendingPathComponent(WidgetSnapshot.fileName),
              let data = try? Data(contentsOf: url),
              let snapshot = WidgetSnapshot.decode(data) else { return .empty(now: now) }
        return snapshot
    }

    func placeholder(in context: Context) -> SnapshotEntry {
        SnapshotEntry(date: Date(), snapshot: WidgetSnapshot(
            generatedAt: Date(), weekMinutes: 90, streak: 3,
            nextTitle: "Walk", nextActivityID: "walk", nextStart: Date().addingTimeInterval(3600)))
    }

    func getSnapshot(in context: Context, completion: @escaping (SnapshotEntry) -> Void) {
        let now = Date()
        completion(SnapshotEntry(date: now, snapshot: context.isPreview ? placeholder(in: context).snapshot : current(now)))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<SnapshotEntry>) -> Void) {
        let now = Date()
        let entry = SnapshotEntry(date: now, snapshot: current(now))
        // Refresh when the next event starts, or in 30 minutes, whichever is first.
        let soon = now.addingTimeInterval(30 * 60)
        let refresh = entry.snapshot.nextStart.map { min($0, soon) } ?? soon
        completion(Timeline(entries: [entry], policy: .after(max(refresh, now.addingTimeInterval(60)))))
    }
}

struct PonumikaWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: SnapshotEntry

    private var next: String {
        guard let title = entry.snapshot.nextTitle else { return "Nothing scheduled" }
        return title
    }

    var body: some View {
        switch family {
        case .accessoryInline:
            if let start = entry.snapshot.nextStart {
                Text("\(next) \(start, style: .time)")
            } else {
                Text("\(entry.snapshot.weekMinutes) min this week")
            }
        case .accessoryCircular:
            VStack(spacing: 0) {
                Text("\(entry.snapshot.weekMinutes)").font(.headline).minimumScaleFactor(0.6)
                Text("min").font(.caption2)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Active minutes this week")
            .accessibilityValue("\(entry.snapshot.weekMinutes)")
        case .accessoryRectangular:
            VStack(alignment: .leading) {
                Text(next).font(.headline).lineLimit(1)
                if let start = entry.snapshot.nextStart {
                    Text(start, style: .time).font(.caption)
                }
                Text("\(entry.snapshot.weekMinutes) min this week").font(.caption2)
            }
            .widgetAccentable()
        default:
            VStack(alignment: .leading, spacing: 4) {
                Text("Next").font(.caption).foregroundStyle(.secondary)
                Text(next).font(.headline).lineLimit(2)
                if let start = entry.snapshot.nextStart {
                    Text(start, style: .time).font(.subheadline)
                }
                Spacer(minLength: 0)
                Text("\(entry.snapshot.weekMinutes) min this week").font(.caption)
                if entry.snapshot.streak > 1 {
                    Text("\(entry.snapshot.streak) day streak").font(.caption2).foregroundStyle(.secondary)
                }
            }
        }
    }
}

struct PonumikaWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "guru.parso.ponumika.next", provider: SnapshotProvider()) { entry in
            PonumikaWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Ponumika")
        .description("What is next on your schedule and this week's active minutes.")
        #if os(watchOS)
        .supportedFamilies([.accessoryCircular, .accessoryRectangular, .accessoryInline])
        #else
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular, .accessoryRectangular, .accessoryInline])
        #endif
    }
}

@main
struct PonumikaWidgetBundle: WidgetBundle {
    var body: some Widget { PonumikaWidget() }
}
