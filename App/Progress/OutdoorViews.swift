import PonumikaCore
import SwiftUI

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
