import SwiftUI
import PonumikaCore
import PonumikaExercises

/// Strength, as in the prototype: opens on three moves and starts at once. Figure, one
/// exercise, reps and weight, Log set, what is next. Rest is a clock and Skip rest.
/// The list of exercises is behind "More options" and the ⋯ menu.
struct StrengthFlowView: View {
    let plan: RunPlan
    let history: HistoryStore
    @State private var workout: StrengthWorkout
    @State private var goal: StrengthGoal = .muscle
    @State private var session: RunSession
    @State private var adding = false
    @State private var showHow = false
    @State private var entry = SetEntry()
    @State private var summary: Int?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("units.weight") private var unitRaw = WeightUnit.lb.rawValue
    private let library = try? ExerciseLibrary.bundled()

    init(plan: RunPlan, history: HistoryStore, skipSetup: Bool = false) {
        self.plan = plan
        self.history = history
        _session = State(initialValue: plan.newSession(at: Date()))
        var w = StrengthWorkout()
        let gear = Set((UserDefaults.standard.string(forKey: "equip.selected") ?? "").split(separator: ",").map(String.init))
        let day = Int(Date().timeIntervalSince1970 / 86_400)
        for e in (try? ExerciseLibrary.bundled())?.starter(equipment: gear, day: day) ?? [] {
            w.add(Self.item(e, goal: .muscle))
        }
        if skipSetup, !w.items.isEmpty {
            w.start()
            if let first = w.current {
                _entry = State(initialValue: SetEntry.next(after: nil, rangeLow: first.reps.lowerBound, carriedWeight: 0))
            }
        }
        _workout = State(initialValue: w)
    }

    private static func item(_ e: ExerciseSummary, goal: StrengthGoal) -> PlannedExercise {
        PlannedExercise.make(exerciseID: e.id, name: e.name, compound: e.mechanic == "compound",
                             stretching: e.category == "stretching", goal: goal)
    }

    var body: some View {
        withTokens { tk in
            Group {
                if let summary {
                    RunSummary(entry: plan.entry, seconds: summary, tokens: tk) { dismiss() }
                } else if !workout.isRunning {
                    planner(tk)
                } else {
                    TimelineView(.periodic(from: .now, by: 0.5)) { ctx in running(tk, now: ctx.date) }
                        .onAppear { SoundPlayer.shared.play(.start, activityID: plan.entry.id) }
                }
            }
            .runPage(tk)
            .sheet(isPresented: $adding) {
                if let library { ExercisePickerView(library: library) { workout.add(Self.item($0, goal: goal)) } }
            }
            .sheet(isPresented: $showHow) {
                if let id = workout.current?.exerciseID, let e = library?.exercise(id: id) {
                    NavigationStack { ExerciseDetailView(exercise: e) }
                }
            }
        }
    }

    private var unit: WeightUnit { WeightUnit(rawValue: unitRaw) ?? .lb }

    // MARK: Planner

    private func planner(_ tk: Tokens) -> some View {
        VStack(spacing: Space.s3) {
            Text("Strength").font(tk.title).padding(.top, Space.s4)
            Picker("Goal", selection: $goal) {
                ForEach(StrengthGoal.allCases, id: \.self) { Text($0.title).tag($0) }
            }
            .pickerStyle(.segmented)
            .onChange(of: goal) { _, new in
                // The same exercises, with the new goal's sets and reps.
                let chosen = workout.items.compactMap { library?.exercise(id: $0.exerciseID) }
                workout = StrengthWorkout(items: chosen.map { Self.item($0, goal: new) })
            }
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
            AccentButton(title: "Start", tokens: tk, enabled: !workout.items.isEmpty) {
                session = plan.newSession(at: Date())
                workout.start()
                prefill()
            }
            PlainAction(title: "Close", tokens: tk) { dismiss() }
        }
    }

    // MARK: Running

    private func running(_ tk: Tokens, now: Date) -> some View {
        let sets = max(1, workout.items.reduce(0) { $0 + $1.sets })
        let done = workout.items.reduce(0) { $0 + $1.done.count }
        let rest = workout.isComplete ? nil : workout.restRemaining(at: now)
        return VStack(spacing: Space.s3) {
            RunTopBar(progress: Double(done) / Double(sets), tokens: tk, back: finish) {
                HStack(spacing: Space.s2) {
                    Text(ClockText.text(seconds: session.elapsed(at: now))).accessibilityLabel("Time so far")
                    Menu {
                        Button("Add exercise") { adding = true }
                        if let i = workout.items.indices.contains(workout.currentIndex) ? workout.currentIndex : nil, workout.items.count > 1 {
                            Button("Remove this exercise", role: .destructive) { workout.remove(at: i); prefill() }
                        }
                    } label: {
                        Image(systemName: "ellipsis").frame(minWidth: tk.tapTarget, minHeight: tk.tapTarget)
                    }
                    .accessibilityLabel("More")
                }
            }
            TimelineView(.animation(minimumInterval: reduceMotion ? 1 : 1.0 / 15)) { ctx in
                SceneCard(entry: plan.entry, seconds: session.elapsedExact(at: ctx.date), height: 170, tokens: tk)
            }
            .frame(maxHeight: 170)
            if workout.isComplete {
                Spacer()
                Text("All sets done.").font(tk.title)
                Spacer()
                AccentButton(title: "Done", tokens: tk, action: finish)
            } else if let rest {
                resting(rest, tk)
            } else {
                working(tk)
            }
        }
    }

    @ViewBuilder private func working(_ tk: Tokens) -> some View {
        let item = workout.current
        Button { showHow = true } label: {
            HStack {
                Text(name(item?.exerciseID ?? "")).font(tk.bodyStrong).multilineTextAlignment(.leading)
                Spacer()
                Image(systemName: "info.circle").font(tk.body).foregroundStyle(tk.accent).accessibilityHidden(true)
            }
            .frame(minHeight: tk.tapTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint("How to do it")
        Text("Exercise \(workout.currentIndex + 1) of \(workout.items.count) · set \(min((item?.done.count ?? 0) + 1, item?.sets ?? 1)) of \(item?.sets ?? 1) · \(item?.reps.lowerBound ?? 0)–\(item?.reps.upperBound ?? 0)\(item?.isTimed == true ? " s" : " reps")")
            .font(tk.caption).foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
        ValueStepper(title: "Weight", unit: unit.longName,
                     value: Binding(get: { unit.display(pounds: entry.weight) },
                                    set: { entry.weight = max(0, unit.pounds(fromDisplay: $0)) }),
                     step: unit.step, tokens: tk)
        ValueStepper(title: "Reps", unit: "reps",
                     value: Binding(get: { Double(entry.reps) }, set: { entry.reps = max(0, Int($0)) }),
                     step: 1, tokens: tk)
        if let i = workout.nextUnfinished(after: workout.currentIndex), i != workout.currentIndex {
            NextRow(title: name(workout.items[i].exerciseID), tokens: tk)
        }
        Spacer(minLength: 0)
        AccentButton(title: "Log set", tokens: tk) {
            workout.logSet(reps: entry.reps, weight: entry.weight, at: Date())
            prefill()
        }
        PlainAction(title: "End", tokens: tk, action: finish)
    }

    @ViewBuilder private func resting(_ seconds: Int, _ tk: Tokens) -> some View {
        Spacer(minLength: 0)
        Text("REST").font(tk.captionStrong).foregroundStyle(.secondary)
        Text(ClockText.text(seconds: seconds)).font(tk.clock).monospacedDigit()
            .accessibilityLabel("Rest left")
            .accessibilityValue(ClockText.spoken(seconds: seconds))
            .accessibilityAddTraits(.updatesFrequently)
        if let next = workout.current {
            NextRow(title: name(next.exerciseID), detail: "Set \(next.done.count + 1) of \(next.sets)", tokens: tk)
        }
        Spacer(minLength: 0)
        AccentButton(title: "Skip rest", tokens: tk) {
            workout.skipRest()
            SoundPlayer.shared.play(.change, activityID: plan.entry.id)
        }
        PlainAction(title: "End", tokens: tk, action: finish)
    }

    // MARK: Logic glue

    private func name(_ id: String) -> String { library?.exercise(id: id)?.name ?? id }

    /// Start the next set from what was just done, or the rep range's low end.
    private func prefill() {
        if let item = workout.current {
            entry = SetEntry.next(after: item.done.last, rangeLow: item.reps.lowerBound, carriedWeight: entry.weight)
        }
    }

    private func finish() {
        let now = Date()
        session.finish(at: now)
        if history.record(session, at: now) { summary = session.elapsed(at: now) } else { dismiss() }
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
