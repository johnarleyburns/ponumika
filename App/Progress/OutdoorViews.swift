import PonumikaCore
import SwiftUI

/// One finished activity: its route, its numbers and its sets, whichever it has.
struct OutdoorDetailView: View {
    let record: RunRecord
    let name: String
    @State private var points: [RoutePoint] = []
    private let unit = DistanceUnit(locale: .current)
    @AppStorage("units.weight") private var weightRaw = WeightUnit.lb.rawValue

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
                ForEach(record.strength ?? []) { e in
                    Section(e.name.isEmpty ? e.exerciseID : e.name) {
                        ForEach(Array(e.sets.enumerated()), id: \.offset) { i, set in
                            LabeledContent("Set \(i + 1)", value: set.text(unit: WeightUnit(rawValue: weightRaw) ?? .lb,
                                                                          timed: e.isTimed))
                        }
                    }
                    .font(tk.body)
                }
                if let zones = record.heart?.zones, zones.count == 5, zones.reduce(0, +) > 0 {
                    Section("Heart rate zones") {
                        ForEach(1...5, id: \.self) { z in zone(z, seconds: zones[z - 1], of: zones.reduce(0, +), tk) }
                    }
                }
            }
            .navigationTitle(name)
            .task { points = RouteStorage.app.route(id: record.id) ?? [] }
        }
    }

    private func zone(_ z: Int, seconds: Int, of total: Int, _ tk: Tokens) -> some View {
        VStack(alignment: .leading, spacing: Space.s1) {
            HStack {
                Text("Z\(z) \(HeartZones.names[z - 1])")
                Spacer()
                Text(ClockText.text(seconds: seconds)).monospacedDigit().foregroundStyle(.secondary)
            }
            ProgressView(value: Double(seconds), total: Double(max(1, total))).tint(tk.accent)
                .accessibilityHidden(true)
        }
        .font(tk.body)
        .accessibilityElement(children: .combine)
    }
}
