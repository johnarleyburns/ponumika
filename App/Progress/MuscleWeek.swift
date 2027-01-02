import PonumikaCore
import SwiftUI

/// Strength, this week: which muscles, and how many sets each group had.
struct MuscleWeek: View {
    let records: [RunRecord]
    let tokens: Tokens
    @State private var coverage: MuscleCoverage?
    @State private var asList = false

    var body: some View {
        VStack(alignment: .leading, spacing: Space.s3) {
            if let c = coverage, !c.isEmpty {
                Text("MUSCLES THIS WEEK").font(tokens.captionStrong).foregroundStyle(.secondary).accessibilityAddTraits(.isHeader)
                Picker("Show as", selection: $asList) { Text("Map").tag(false); Text("Sets").tag(true) }
                    .pickerStyle(.segmented)
                if asList { list(c) } else {
                    MuscleMapView(map: c.map, labels: true, tokens: tokens)
                    MuscleLegend(map: c.map, tokens: tokens)
                }
            }
        }
        .task(id: records.count) {
            let all = records, today = CalendarView.today()
            coverage = await Task.detached(priority: .userInitiated) {
                MuscleCoverage.week(all, today: today) { id in
                    guard let e = StrengthToday.library?.exercise(id: id), e.category != "stretching" else { return nil }
                    return MuscleMap(primary: e.primaryMuscles, secondary: e.secondaryMuscles)
                }
            }.value
        }
    }

    private func list(_ c: MuscleCoverage) -> some View {
        let most = max(1, c.groups.map(\.sets).max() ?? 1)
        return VStack(alignment: .leading, spacing: Space.s2) {
            ForEach(c.groups) { g in
                HStack(spacing: Space.s3) {
                    Text(g.name).frame(width: 100 * tokens.scale, alignment: .leading)
                    GeometryReader { box in
                        Capsule().fill(g.sets > 0 ? tokens.accent : Color.secondary.opacity(0.25))
                            .frame(width: max(Space.s2, box.size.width * g.sets / most), height: Space.s2)
                            .frame(maxHeight: .infinity)
                    }
                    .accessibilityHidden(true)
                    Text(g.sets.formatted(.number.precision(.fractionLength(0...1)))).monospacedDigit()
                }
                .accessibilityElement(children: .combine)
                .accessibilityValue("sets")
            }
            Text("A set counts whole for the muscles an exercise trains directly and half for those that help.")
                .font(tokens.caption).foregroundStyle(.secondary)
        }
        .font(tokens.body)
    }
}
