import PonumikaCore
import SwiftUI

/// Walks, runs and rides recorded with GPS, newest first. Hidden until there is one.
struct OutdoorList: View {
    let records: [RunRecord]
    let name: (String) -> String
    let tokens: Tokens
    private let unit = DistanceUnit(locale: .current)

    var body: some View {
        let rows = records.filter { $0.outdoor != nil }.sorted { $0.startedAt > $1.startedAt }.prefix(20)
        if !rows.isEmpty {
            Text("OUTDOORS").font(tokens.captionStrong).foregroundStyle(.secondary)
            VStack(spacing: 0) {
                ForEach(rows) { r in
                    NavigationLink {
                        OutdoorDetailView(record: r, name: name(r.activityID))
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 0) {
                                Text(name(r.activityID)).font(tokens.body)
                                Text(r.startedAt, format: .dateTime.weekday().month().day().hour().minute())
                                    .font(tokens.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(unit.distance(r.outdoor?.distanceMeters ?? 0)).font(tokens.bodyStrong).monospacedDigit()
                            Image(systemName: "chevron.right").font(tokens.caption).foregroundStyle(.secondary)
                                .accessibilityHidden(true)
                        }
                        .padding(.horizontal, Space.s4)
                        .frame(minHeight: tokens.tapTarget + Space.s2)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    if r.id != rows.last?.id { Divider().padding(.leading, Space.s4) }
                }
            }
            .background(Color(.secondarySystemGroupedBackground),
                        in: RoundedRectangle(cornerRadius: tokens.cardRadius, style: .continuous))
        }
    }
}

/// One outdoor activity: its route and its numbers.
struct OutdoorDetailView: View {
    let record: RunRecord
    let name: String
    @State private var points: [RoutePoint] = []
    private let unit = DistanceUnit(locale: .current)

    var body: some View {
        withTokens { tk in
            List {
                if points.count > 1 {
                    Section {
                        RouteMap(points: points, live: false, tokens: tk)
                            .frame(height: 300)
                            .listRowInsets(EdgeInsets())
                            .accessibilityLabel("Route map")
                    }
                }
                Section {
                    LabeledContent("Time", value: ClockText.text(seconds: record.seconds))
                    if let o = record.outdoor {
                        LabeledContent("Distance", value: unit.distance(o.distanceMeters))
                        LabeledContent("Average pace",
                                       value: unit.pace(secondsPerKilometer: o.averagePace(seconds: record.seconds)))
                        if let e = o.elevation {
                            LabeledContent("Climb", value: unit.height(e.gain))
                            LabeledContent("Descent", value: unit.height(e.loss))
                        }
                    }
                    if let h = record.heart {
                        LabeledContent("Average heart rate", value: "\(h.average)")
                        LabeledContent("Highest heart rate", value: "\(h.highest)")
                    }
                }
                .font(tk.body)
            }
            .navigationTitle(name)
            .task { points = RouteStorage.app.route(id: record.id) ?? [] }
        }
    }
}
