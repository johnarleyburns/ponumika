import SwiftUI
import PonumikaCore

/// Strength on the Watch. Set entry: two boxes (reps, weight); the bottom bar is
/// − ✓ + (± 1 rep or ± 5 lb on the selected box); the crown moves reps by 1 and
/// weight by 0.5. Rest is a single large green check. No hint text, no top buttons.
struct WatchStrengthView: View {
    let history: HistoryStore
    private let entryPlan: RunPlan
    @State private var workout: StrengthWorkout
    @State private var entry = SetEntry()
    @State private var crown = 0.0
    @State private var lastCrown = 0.0
    @State private var session: RunSession
    @Environment(\.dismiss) private var dismiss

    /// `plan` comes from the phone when it has one; otherwise the Watch runs free sets.
    init(plan: StrengthWorkout?, runPlan: RunPlan, history: HistoryStore) {
        self.history = history
        entryPlan = runPlan
        let w = plan ?? StrengthWorkout(items: [PlannedExercise.freeSets])
        _workout = State(initialValue: w)
        _session = State(initialValue: runPlan.newSession(at: Date()))
    }

    var body: some View {
        withTokens { tk in
            TimelineView(.periodic(from: .now, by: 0.5)) { ctx in
                Group {
                    if workout.isComplete {
                        finished(tk)
                    } else if let rest = workout.restRemaining(at: ctx.date) {
                        resting(rest, tk, now: ctx.date)
                    } else {
                        working(tk, now: ctx.date)
                    }
                }
            }
            .navigationBarBackButtonHidden(true)
            .healthWorkout(entryPlan.entry, paused: false) { workout.isComplete }
            .onAppear {
                workout.start()
                resetEntry()
            }
        }
    }

    private func working(_ tk: Tokens, now: Date) -> some View {
        let item = workout.current
        return VStack(spacing: Space.s1) {
            Text(item?.name.isEmpty == false ? item!.name : (item?.exerciseID ?? ""))
                .font(tk.bodyStrong).lineLimit(1)
            Text("Set \(min((item?.done.count ?? 0) + 1, item?.sets ?? 1))")
                .font(tk.caption).foregroundStyle(.secondary)
            HeartRateLine(now: now, tokens: tk)
            HStack(spacing: Space.s2) {
                box("\(entry.reps)", unit: "reps", selected: entry.focus == .reps, tk) { entry.focus = .reps }
                box(entry.weight.formatted(), unit: "lb", selected: entry.focus == .weight, tk) { entry.focus = .weight }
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
                    workout.logSet(reps: entry.reps, weight: entry.weight, at: Date())
                    resetEntry()
                }
                bar("plus", "More \(focusName)", tk) { entry.press(1) }
            }
        }
    }

    private func resting(_ seconds: Int, _ tk: Tokens, now: Date) -> some View {
        VStack(spacing: Space.s1) {
            Text(ClockText.text(seconds: seconds)).font(tk.title).monospacedDigit()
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
                Text(unit).font(tk.caption)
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
        entry = SetEntry.next(after: item.done.last, rangeLow: item.reps.lowerBound, carriedWeight: entry.weight)
    }

    /// The Watch has its own history until it syncs with the phone.
    private func finish() {
        session.finish(at: Date())
        history.record(session, at: Date(), heart: WatchWorkout.shared.heart)
        dismiss()
    }
}
