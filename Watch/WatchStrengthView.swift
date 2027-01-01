import SwiftUI
import PonumikaCore

/// Strength on the Watch. Set entry: two boxes (reps, weight); the bottom bar is
/// − ✓ + (± 1 rep or ± 5 lb on the selected box); the crown moves reps by 1 and
/// weight by 0.5. Rest is a single large green check. No hint text, no top buttons.
struct WatchStrengthView: View {
    let history: HistoryStore
    private let entryPlan: RunPlan
    /// The last set of each exercise, from the iPhone.
    private let last: [String: LoggedSet]
    @AppStorage("units.weight") private var unitRaw = WeightUnit.lb.rawValue
    @State private var workout: StrengthWorkout
    @State private var entry = SetEntry()
    @State private var crown = 0.0
    @State private var lastCrown = 0.0
    @State private var session: RunSession
    @State private var recordID = UUID().uuidString
    @State private var kept: Bool?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dismiss) private var dismiss

    /// `plan` comes from the iPhone when it has sent one; otherwise the Watch runs free sets.
    init(plan: StrengthPlans.Day?, runPlan: RunPlan, history: HistoryStore) {
        self.history = history
        entryPlan = runPlan
        last = plan?.last ?? [:]
        let w = StrengthWorkout(items: plan?.items ?? [PlannedExercise.freeSets])
        _workout = State(initialValue: w)
        _session = State(initialValue: runPlan.newSession(at: Date()))
    }

    var body: some View {
        withTokens { tk in
            if let kept {
                WatchSummary(name: "Strength", seconds: session.elapsed(at: Date()), kept: kept, tokens: tk,
                             done: { dismiss() }) {
                    WatchFact("Sets", "\(workout.items.reduce(0) { $0 + $1.done.count })", tk)
                }
            } else {
            TimelineView(.periodic(from: .now, by: 0.5)) { ctx in
                let elapsed = session.elapsed(at: ctx.date)
                WatchRunPages(name: "Strength", paused: session.state == .paused, tokens: tk,
                              toggle: toggle, save: finish, discard: discard) {
                    Group {
                        if workout.isComplete {
                            finished(tk)
                        } else if let rest = workout.restRemaining(at: ctx.date) {
                            resting(rest, tk, now: ctx.date)
                        } else {
                            working(tk, now: ctx.date)
                        }
                    }
                } extra: {
                    TimelineView(.animation(minimumInterval: reduceMotion ? 1 : 1.0 / 10)) { inner in
                        WatchMetrics(entry: entryPlan.entry, label: "Strength", clock: ClockText.text(seconds: elapsed),
                                     spoken: ClockText.spoken(seconds: elapsed), progress: nil,
                                     line: "\(workout.items.reduce(0) { $0 + $1.done.count }) sets done",
                                     seconds: session.elapsedExact(at: inner.date), paused: session.state == .paused,
                                     now: ctx.date, tokens: tk)
                    }
                    .tag(2)
                }
            }
            .healthWorkout(entryPlan.entry, paused: session.state == .paused) { workout.isComplete }
            .onAppear {
                guard !workout.isRunning else { return }
                workout.start()
                resetEntry()
            }
            }
        }
    }

    private func working(_ tk: Tokens, now: Date) -> some View {
        let item = workout.current
        return VStack(spacing: Space.s1) {
            Text(item?.name.isEmpty == false ? item!.name : (item?.exerciseID ?? ""))
                .font(tk.bodyStrong).lineLimit(1)
            Text(setLine(item))
                .font(tk.caption).foregroundStyle(.secondary)
            HeartRateLine(now: now, tokens: tk)
            HStack(spacing: Space.s2) {
                // As in the prototype: weight, then reps. No weight is bodyweight.
                box(entry.weight > 0 ? entry.weight.formatted() : "BW", unit: entry.weight > 0 ? unit.title : "bodyweight",
                    selected: entry.focus == .weight, tk) { entry.focus = .weight }
                box("\(entry.reps)", unit: "reps", selected: entry.focus == .reps, tk) { entry.focus = .reps }
            }
            Spacer(minLength: 0)
        }
        .focusable()
        .digitalCrownRotation($crown, from: -10_000, through: 10_000, by: 1, sensitivity: .medium, isContinuous: true)
        .onChange(of: crown) { _, new in
            let detents = Int((new - lastCrown).rounded())
            if detents != 0 { entry.turnCrown(detents); lastCrown = new }
        }
        .safeAreaInset(edge: .bottom) {
            HStack(spacing: Space.s2) {
                bar("minus", "Less \(focusName)", tk) { entry.press(-1) }
                bar("checkmark", "Log set", tk, green: true) {
                    workout.logSet(reps: entry.reps, weight: unit.pounds(fromDisplay: entry.weight), at: Date())
                    history.checkpoint(session, at: Date(), id: recordID, strength: workout.logged)
                    resetEntry()
                }
                bar("plus", "More \(focusName)", tk) { entry.press(1) }
            }
        }
    }

    private func resting(_ seconds: Int, _ tk: Tokens, now: Date) -> some View {
        VStack(spacing: Space.s1) {
            Text("Rest").font(tk.caption).foregroundStyle(.secondary)
            CountdownRing(left: seconds, total: max(seconds, workout.current?.restSeconds ?? seconds), color: tk.caution, tokens: tk)
            HeartRateLine(now: now, tokens: tk)
            if let next = workout.current {
                Text("Next: \(next.name.isEmpty ? next.exerciseID : next.name)").font(tk.caption).lineLimit(1)
            }
            Spacer(minLength: 0)
        }
        .safeAreaInset(edge: .bottom) {
            bar("checkmark", "Skip rest", tk, green: true) { workout.skipRest(); resetEntry() }
        }
    }

    private func finished(_ tk: Tokens) -> some View {
        VStack {
            Spacer()
            Text("Done").font(tk.title)
            Spacer()
        }
        .safeAreaInset(edge: .bottom) {
            bar("checkmark", "Finish", tk, green: true) { finish() }
        }
    }

    private func box(_ value: String, unit: String, selected: Bool, _ tk: Tokens, tap: @escaping () -> Void) -> some View {
        Button(action: tap) {
            VStack(spacing: 0) {
                Text(value).font(tk.title).monospacedDigit()
                Text(unit).font(tk.caption).lineLimit(1).minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity, minHeight: tk.ctaHeight)
            .background(selected ? tk.good.opacity(0.35) : Color.secondary.opacity(0.2),
                        in: RoundedRectangle(cornerRadius: tk.controlRadius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: tk.controlRadius, style: .continuous)
                .stroke(selected ? tk.accent : Color.clear, lineWidth: 2))
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(unit)
        .accessibilityValue(value)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    @ViewBuilder
    private func bar(_ symbol: String, _ label: String, _ tk: Tokens, green: Bool = false,
                     action: @escaping () -> Void) -> some View {
        let button = Button(action: action) {
            Image(systemName: symbol).font(tk.bodyStrong)
                .frame(maxWidth: .infinity, minHeight: tk.ctaHeight)
        }
        if green {
            button.buttonStyle(.glassProminent).tint(tk.good).foregroundStyle(tk.onGradient).accessibilityLabel(label)
        } else {
            button.buttonStyle(.glass).accessibilityLabel(label)
        }
    }

    private var focusName: String { entry.focus == .reps ? "reps" : "weight" }

    private func resetEntry() {
        guard let item = workout.current else { return }
        // The boxes work in the unit on screen; what is logged is in pounds.
        let before = (item.done.last ?? last[item.exerciseID]).map {
            LoggedSet(reps: $0.reps, weight: unit.display(pounds: $0.weight))
        }
        entry = SetEntry.next(after: before, rangeLow: item.reps.lowerBound, carriedWeight: 0, useMetric: unit == .kg)
    }

    private var unit: WeightUnit { WeightUnit(rawValue: unitRaw) ?? .lb }

    private func setLine(_ item: PlannedExercise?) -> String {
        guard let item else { return "" }
        let n = min(item.done.count + 1, item.sets)
        return item.exerciseID == PlannedExercise.freeSets.exerciseID ? "Set \(n)"
            : "Set \(n) of \(item.sets) · \(workout.currentIndex + 1)/\(workout.items.count)"
    }

    private func toggle() {
        if session.state == .paused { session.resume(at: Date()) } else { session.pause(at: Date()) }
    }

    private func finish() {
        guard kept == nil else { return }
        let now = Date()
        session.finish(at: now)
        let saved = history.record(session, at: now, id: recordID, heart: WatchWorkout.shared.heart, strength: workout.logged)
        WatchWorkout.shared.finish(save: session.elapsed(at: now) >= RunRecord.minimumSeconds)
        if saved { history.clearCheckpoint() }
        kept = saved
    }

    private func discard() {
        history.clearCheckpoint()
        WatchWorkout.shared.finish(save: false)
        dismiss()
    }
}
