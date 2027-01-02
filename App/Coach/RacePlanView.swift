import PonumikaCore
import SwiftUI

/// The longest run of each week until your race. It counts from this week and your longest
/// recent run, so it follows what you really did.
struct RacePlanView: View {
    let history: HistoryStore
    @AppStorage("race.goal") private var goal = RaceGoal.tenK
    @AppStorage("race.day") private var day = ""
    /// 0 means: take it from your runs.
    @AppStorage("race.longest") private var chosen = 0.0
    private let unit = DistanceUnit(locale: .current)

    private var today: ISODay? { ISODay(date: Date(), calendar: .current) }
    private var recorded: Double? { RacePlan.longestRun(in: history.records, now: Date()) }
    private var longest: Double { chosen > 0 ? chosen : max(RacePlan.shortest, recorded ?? 0) }
    private var weeks: Int? {
        guard let today else { return nil }
        return ISODay(day).map { RacePlan.weeks(from: today, to: $0) } ?? 12
    }

    private func text(_ m: Double) -> String {
        (m / unit.meters).formatted(.number.precision(.fractionLength(0...1))) + " " + unit.short
    }

    var body: some View {
        withTokens { tk in
            List {
                Section {
                    Picker("Race", selection: $goal) { ForEach(RaceGoal.allCases, id: \.self) { Text($0.title).tag($0) } }
                    DatePicker("Race day", selection: raceDate, displayedComponents: .date)
                    Stepper(value: Binding(get: { (longest / unit.meters).rounded() }, set: { chosen = $0 * unit.meters }), in: 2...60) {
                        VStack(alignment: .leading, spacing: 0) {
                            Text("Longest run, last 30 days")
                            Text(text(longest) + (chosen > 0 || recorded == nil ? "" : ", from your runs")).font(tk.caption).foregroundStyle(.secondary)
                        }
                    }
                    if chosen > 0, let recorded { Button("Use your recorded \(text(recorded))") { chosen = 0 } }
                }
                if let weeks {
                    plan(RacePlan(goal: goal, weeks: weeks, longest: longest), tk)
                } else {
                    Section { Text("That day has passed. Choose your next race day.").foregroundStyle(.secondary) }
                }
                Section {
                    ForEach(RacePlan.science, id: \.claim) { s in
                        VStack(alignment: .leading, spacing: Space.s1) {
                            Text(s.claim)
                            Text(s.detail).font(tk.caption).foregroundStyle(.secondary)
                            if let url = s.source.url { Link(s.source.title, destination: url).font(tk.caption) }
                        }
                    }
                } header: {
                    Text("The science")
                } footer: {
                    Text(goal.isTriathlon ? "This plans the run only. Ride and swim are yours to plan." : "Most runs stay easy; this plans only the longest one of each week. Ask your doctor before training for a race if you have a health condition.")
                }
            }
            .font(tk.body)
            .navigationTitle("Race plan")
        }
    }

    private var raceDate: Binding<Date> {
        Binding(get: {
            guard let d = ISODay(day) else { return Calendar.current.date(byAdding: .weekOfYear, value: 11, to: Date()) ?? Date() }
            return Calendar.current.date(from: DateComponents(year: d.year, month: d.month, day: d.day)) ?? Date()
        }, set: { day = ISODay(date: $0, calendar: .current).map(\.description) ?? "" })
    }

    private func plan(_ p: RacePlan, _ tk: Tokens) -> some View {
        Section {
            ForEach(p.weeks) { w in
                HStack(spacing: Space.s3) {
                    Text(w.id == p.weeks.count ? "Race week" : w.id == 1 ? "This week" : "Week \(w.id)")
                        .frame(width: 92 * tk.scale, alignment: .leading)
                    GeometryReader { g in
                        Capsule().fill(w.phase == .build ? tk.accent : tk.accent.opacity(0.45))
                            .frame(width: max(Space.s2, g.size.width * w.meters / max(1, p.longest)), height: Space.s2)
                            .frame(maxHeight: .infinity)
                    }
                    .accessibilityHidden(true)
                    Text(text(w.meters)).monospacedDigit().frame(minWidth: 64 * tk.scale, alignment: .trailing)
                }
                .accessibilityElement(children: .combine)
                .accessibilityValue(w.phase.rawValue)
            }
        } header: {
            Text("Longest run each week")
        } footer: {
            Text((p.fallsShort ? "In this time you reach \(text(p.longest)), short of the \(text(goal.longestRun)) a \(goal.title.lowercased()) plan usually builds to. " : "")
                 + "Paler weeks are lighter: every fourth, and the taper before the race. In race week it is the longest run before race day.")
        }
    }
}
