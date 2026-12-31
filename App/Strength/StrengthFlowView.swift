import SwiftUI
import PonumikaCore
import PonumikaExercises

/// Strength: pick exercises (or leave it empty and add as you go), then work
/// through sets and rests. One primary button on each screen.
struct StrengthFlowView: View {
    let plan: RunPlan
    let history: HistoryStore
    @State private var workout = StrengthWorkout()
    @State private var goal: StrengthGoal = .muscle
    @State private var session: RunSession
    @State private var adding = false
    @State private var entry = SetEntry()
    @Environment(\.dismiss) private var dismiss
    @AppStorage("units.weight") private var unitRaw = WeightUnit.lb.rawValue
    private let library = try? ExerciseLibrary.bundled()

    init(plan: RunPlan, history: HistoryStore) {
        self.plan = plan
        self.history = history
        _session = State(initialValue: plan.newSession(at: Date()))
    }

    var body: some View {
        withTokens { tk in
            VStack(spacing: Space.s4) {
                if !workout.isRunning {
                    planner(tk)
                } else if workout.isComplete {
                    done(tk)
                } else {
                    TimelineView(.periodic(from: .now, by: 0.5)) { ctx in
                        if let rest = workout.restRemaining(at: ctx.date) {
                            resting(rest, tk)
                        } else {
                            working(tk)
                        }
                    }
                }
            }
            .padding(.horizontal, Space.s4)
            .padding(.vertical, Space.s4)
            .frame(maxWidth: tk.contentWidth)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(ActivityBackground(entry: plan.entry, tokens: tk))
            .sheet(isPresented: $adding) {
                if let library { ExercisePickerView(library: library) { add($0, library: library) } }
            }
        }
    }

    private var unit: WeightUnit { WeightUnit(rawValue: unitRaw) ?? .lb }

    // MARK: Planner

    private func planner(_ tk: Tokens) -> some View {
        VStack(spacing: Space.s3) {
            Text("Strength").font(tk.title).foregroundStyle(tk.onGradient)
            Picker("Goal", selection: $goal) {
                ForEach(StrengthGoal.allCases, id: \.self) { Text($0.title).tag($0) }
            }
            .pickerStyle(.segmented)
            List {
                ForEach(Array(workout.items.enumerated()), id: \.offset) { i, item in
                    HStack {
                        Text(name(item.exerciseID)).font(tk.body)
                        Spacer()
                        Text("\(item.sets) × \(item.reps.lowerBound)–\(item.reps.upperBound)")
                            .font(tk.caption).foregroundStyle(.secondary)
                    }
                    .swipeActions { Button("Remove", role: .destructive) { workout.remove(at: i) } }
                }
                Button("Add exercise") { adding = true }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            primary("Start", enabled: !workout.items.isEmpty, tk) {
                workout.start()
                SoundPlayer.shared.play(.start, activityID: plan.entry.id)
                prefill()
            }
            QuietButton(title: "Close", tokens: tk) { dismiss() }
        }
    }

    // MARK: Working

    private func working(_ tk: Tokens) -> some View {
        let item = workout.current
        return VStack(spacing: Space.s4) {
            Text("Set \(min((item?.done.count ?? 0) + 1, item?.sets ?? 1)) of \(item?.sets ?? 1)")
                .font(tk.captionStrong).foregroundStyle(tk.onGradientSecondary)
            Text(name(item?.exerciseID ?? "")).font(tk.title).foregroundStyle(tk.onGradient).multilineTextAlignment(.center)
            Text("Aim for \(item?.reps.lowerBound ?? 0)–\(item?.reps.upperBound ?? 0)\(item?.isTimed == true ? " s" : " reps")")
                .font(tk.caption).foregroundStyle(tk.onGradientSecondary)
            ValueStepper(title: "Reps", unit: "reps",
                         value: Binding(get: { Double(entry.reps) }, set: { entry.reps = max(0, Int($0)) }),
                         step: 1, tokens: tk)
            ValueStepper(title: "Weight", unit: unit.longName,
                         value: Binding(get: { unit.display(pounds: entry.weight) },
                                        set: { entry.weight = max(0, unit.pounds(fromDisplay: $0)) }),
                         step: unit.step, tokens: tk)
            Spacer(minLength: 0)
            checkButton(tk) {
                workout.logSet(reps: entry.reps, weight: entry.weight, at: Date())
                prefill()
            }
        }
    }

    private func resting(_ seconds: Int, _ tk: Tokens) -> some View {
        VStack(spacing: Space.s4) {
            Text("Rest").font(tk.captionStrong).foregroundStyle(tk.onGradientSecondary)
            Text(ClockText.text(seconds: seconds)).font(tk.clock).monospacedDigit().foregroundStyle(tk.onGradient)
            if let next = workout.current { Text("Next: \(name(next.exerciseID))").font(tk.body).foregroundStyle(tk.onGradient) }
            Spacer(minLength: 0)
            checkButton(tk) { workout.skipRest(); SoundPlayer.shared.play(.change, activityID: plan.entry.id) }
        }
    }

    private func done(_ tk: Tokens) -> some View {
        VStack(spacing: Space.s4) {
            Spacer()
            Text("Workout complete.").font(tk.title).foregroundStyle(tk.onGradient)
            Spacer()
            checkButton(tk) { finish() }
        }
    }

    // MARK: Pieces

    private func primary(_ title: String, enabled: Bool, _ tk: Tokens, action: @escaping () -> Void) -> some View {
        PrimaryButton(title: title, tokens: tk, enabled: enabled, action: action)
    }

    private func checkButton(_ tk: Tokens, action: @escaping () -> Void) -> some View {
        CheckButton(label: "Done", tokens: tk, action: action)
    }

    // MARK: Logic glue

    private func name(_ id: String) -> String { library?.exercise(id: id)?.name ?? id }

    /// Start the next set from what was just done, or the rep range's low end.
    private func prefill() {
        if let item = workout.current {
            entry = SetEntry.next(after: item.done.last, rangeLow: item.reps.lowerBound, carriedWeight: entry.weight)
        }
    }

    private func add(_ e: ExerciseSummary, library: ExerciseLibrary) {
        let item = PlannedExercise.make(exerciseID: e.id, name: e.name, compound: e.mechanic == "compound",
                                        stretching: e.category == "stretching", goal: goal)
        workout.add(item)
    }

    private func finish() {
        session.finish(at: Date())
        history.record(session, at: Date())
        dismiss()
    }
}

/// Search the library and tap to add. Stays open so several can be added.
struct ExercisePickerView: View {
    let library: ExerciseLibrary
    let onPick: (ExerciseSummary) -> Void
    @State private var query = ""
    @AppStorage("equip.selected") private var equipment = ""
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List(library.search(query, equipment: Set(equipment.split(separator: ",").map(String.init)), limit: 100)) { e in
                Button { onPick(e) } label: {
                    VStack(alignment: .leading) {
                        Text(e.name)
                        Text(e.primaryMuscles.joined(separator: ", ")).font(.caption).foregroundStyle(.secondary)
                    }
                }
            }
            .searchable(text: $query)
            .navigationTitle("Add")
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
        }
    }
}
