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
    @State private var goal = CoachPrefs.goal.strengthGoal
    @State private var session: RunSession
    @State private var recordID = UUID().uuidString
    @State private var adding = false
    @State private var showHow = false
    @State private var entry = SetEntry()
    /// How hard the next set felt (RPE). Nothing is logged unless it is chosen.
    @State private var effort: Double?
    @State private var summary: Int?
    @State private var pausedAt: Date?
    @State private var heart: HeartSummary?
    @FocusState private var typing: SetField?
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("units.weight") private var unitRaw = WeightUnit.lb.rawValue
    private let library = StrengthToday.library

    init(plan: RunPlan, history: HistoryStore, skipSetup: Bool = false) {
        self.plan = plan
        self.history = history
        _session = State(initialValue: plan.newSession(at: Date()))
        var w = StrengthWorkout()
        if let library = StrengthToday.library {
            for item in StrengthToday.items(library: library, equipment: StrengthToday.equipment,
                                            day: StrengthPlans.day(of: Date())) { w.add(item) }
        }
        if skipSetup, !w.items.isEmpty {
            w.start()
            if let first = w.current {
                _entry = State(initialValue: Self.start(first, history))
            }
        }
        _workout = State(initialValue: w)
    }

    /// The boxes start from this exercise's last set: today's, else from history, else the
    /// low end of the rep range.
    private static func start(_ item: PlannedExercise, _ history: HistoryStore) -> SetEntry {
        let last = item.done.last ?? HistorySummary(records: history.records).lastSet(exerciseID: item.exerciseID)
        return SetEntry.next(after: last, rangeLow: item.reps.lowerBound, carriedWeight: 0)
    }

    var body: some View {
        withTokens { tk in
            Group {
                if let summary {
                    RunSummary(entry: plan.entry, seconds: summary, heart: heart, records: history.records, tokens: tk) { dismiss() }
                } else if !workout.isRunning {
                    planner(tk)
                } else {
                    TimelineView(.periodic(from: .now, by: 0.5)) { ctx in running(tk, now: ctx.date) }
                        .onAppear { SoundPlayer.shared.play(.start, activityID: plan.entry.id) }
                        .heartRate(plan.entry, paused: session.state == .paused)
                }
            }
            .runPage(tk)
            .sheet(isPresented: $adding) {
                if let library { ExercisePickerView(library: library) { workout.add(StrengthToday.item($0, goal: goal)) } }
            }
            .sheet(isPresented: $showHow) {
                if let id = workout.current?.exerciseID, let e = library?.exercise(id: id) {
                    NavigationStack {
                        ExerciseDetailView(exercise: e)
                            .navigationBarTitleDisplayMode(.inline)
                            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { showHow = false } } }
                    }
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
                workout = StrengthWorkout(items: chosen.map { StrengthToday.item($0, goal: new) })
            }
            List {
                ForEach(Array(workout.items.enumerated()), id: \.offset) { i, item in
                    HStack(spacing: Space.s3) {
                        ExerciseThumb(exerciseID: item.exerciseID, tokens: tk)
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
        // While paused the rest clock holds still.
        let rest = workout.isComplete ? nil : workout.restRemaining(at: pausedAt ?? now)
        return VStack(spacing: Space.s3) {
            RunTopBar(progress: Double(done) / Double(sets), title: "Strength · \(workout.items.filter(\.isFinished).count)/\(workout.items.count)",
                      tokens: tk, back: finish) {
                HStack(spacing: Space.s2) {
                    Text(ClockText.text(seconds: session.elapsed(at: now))).opacity(pausedAt == nil ? 1 : 0.5)
                        .accessibilityLabel(pausedAt == nil ? "Time so far" : "Paused. Time so far")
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
                SceneCard(entry: plan.entry, seconds: session.elapsedExact(at: ctx.date), height: 130, tokens: tk)
            }
            .frame(maxHeight: 130)
            HeartLine(now: now, tokens: tk)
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

    /// As in the prototype: one card with the photo, the muscles, the two boxes and Effort.
    /// The card scrolls on small screens and with large text; Log set stays in reach.
    @ViewBuilder private func working(_ tk: Tokens) -> some View {
        let item = workout.current
        let exercise = item.flatMap { library?.exercise(id: $0.exerciseID) }
        ScrollView {
            VStack(spacing: Space.s3) {
                VStack(alignment: .leading, spacing: Space.s3) {
                    if let exercise {
                        HStack(spacing: Space.s2) {
                            ExercisePhotoView(exerciseID: exercise.id, name: exercise.name, tokens: tk)
                            MuscleMapView(map: exercise.muscleMap, tokens: tk).frame(width: 132)
                        }
                        .frame(height: 130)
                    }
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
                    Text("Exercise \(workout.currentIndex + 1) of \(workout.items.count) · set \(min((item?.done.count ?? 0) + 1, item?.sets ?? 1)) of \(item?.sets ?? 1) · \(repsText(item))")
                        .font(tk.caption).foregroundStyle(.secondary)
                    boxes(tk, timed: item?.isTimed == true)
                    effortRow(tk)
                    if let id = item?.exerciseID, let last = HistorySummary(records: history.records).lastSet(exerciseID: id) {
                        Text("Last time: \(last.text(unit: unit, timed: item?.isTimed == true))")
                            .font(tk.caption).foregroundStyle(.secondary)
                    }
                }
                .padding(Space.s3)
                .background(Color(.secondarySystemGroupedBackground),
                            in: RoundedRectangle(cornerRadius: tk.cardRadius, style: .continuous))
                if let i = workout.nextUnfinished(after: workout.currentIndex), i != workout.currentIndex {
                    let next = workout.items[i]
                    NextRow(title: name(next.exerciseID), detail: "\(next.sets) × \(repsText(next))",
                            exerciseID: next.exerciseID, tokens: tk)
                }
            }
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
        .scrollDismissesKeyboard(.interactively)
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") { typing = nil }
            }
        }
        AccentButton(title: "Log set", tokens: tk) {
            typing = nil
            if pausedAt != nil { togglePause() }
            workout.logSet(reps: entry.reps, weight: entry.weight, effort: effort, at: Date())
            history.checkpoint(session, at: Date(), id: recordID, strength: workout.logged)
            prefill()
        }
        pauseAndEnd(tk)
    }

    private func pauseAndEnd(_ tk: Tokens) -> some View {
        HStack {
            PlainAction(title: pausedAt == nil ? "Pause" : "Resume", tokens: tk, action: togglePause)
            PlainAction(title: "End", tokens: tk, action: finish)
        }
    }

    private func togglePause() {
        let now = Date()
        if let since = pausedAt {
            session.resume(at: now)
            workout.resumeRest(pausedAt: since, now: now)
            pausedAt = nil
        } else {
            session.pause(at: now)
            pausedAt = now
        }
    }

    private func repsText(_ item: PlannedExercise?) -> String {
        guard let item else { return "" }
        let low = item.reps.lowerBound, high = item.reps.upperBound
        return (low == high ? "\(low)" : "\(low)–\(high)") + (item.isTimed ? " s" : " reps")
    }

    private func boxes(_ tk: Tokens, timed: Bool) -> some View {
        // Side by side, or one above the other when the text is large.
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: Space.s3)) : AnyLayout(HStackLayout(spacing: Space.s3))
        return layout {
            if !timed {
                NumberBox(title: "Weight (\(unit.title))", spoken: "weight in \(unit.longName)",
                          value: Binding(get: { unit.display(pounds: entry.weight) },
                                         set: { entry.weight = max(0, unit.pounds(fromDisplay: $0)) }),
                          step: unit.step, field: .weight, focus: $typing, tokens: tk)
            }
            NumberBox(title: timed ? "Seconds" : "Reps", spoken: timed ? "seconds" : "reps",
                      value: Binding(get: { Double(entry.reps) }, set: { entry.reps = max(0, Int($0)) }),
                      step: timed ? 5 : 1, field: .reps, focus: $typing, tokens: tk)
        }
    }

    /// Optional, as in the prototype: 10 is nothing left, 7 is three more reps in hand.
    private func effortRow(_ tk: Tokens) -> some View {
        Menu {
            Picker("Effort", selection: $effort) {
                Text("Not set").tag(Double?.none)
                ForEach([10.0, 9, 8, 7, 6, 5], id: \.self) { n in
                    Text(n == 10 ? "10 · nothing left" : "\(n.formatted()) · \(Int(10 - n)) more in hand").tag(Double?.some(n))
                }
            }
        } label: {
            HStack {
                Text("Effort").font(tk.body)
                Spacer()
                Text(effort.map { "RPE \($0.formatted())" } ?? "Not set").font(tk.body).foregroundStyle(.secondary)
                Image(systemName: "chevron.up.chevron.down").font(tk.caption).foregroundStyle(.secondary)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, Space.s3)
            .frame(minHeight: tk.tapTarget)
            .background(Color.secondary.opacity(0.15), in: RoundedRectangle(cornerRadius: tk.controlRadius, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Effort")
        .accessibilityValue(effort.map { "\($0.formatted()) out of 10" } ?? "Not set")
    }

    @ViewBuilder private func resting(_ seconds: Int, _ tk: Tokens) -> some View {
        Spacer(minLength: 0)
        Text("REST").font(tk.captionStrong).foregroundStyle(.secondary)
        Text(ClockText.text(seconds: seconds)).font(tk.clock).monospacedDigit()
            .accessibilityLabel("Rest left")
            .accessibilityValue(ClockText.spoken(seconds: seconds))
            .accessibilityAddTraits(.updatesFrequently)
        if let next = workout.current {
            NextRow(title: name(next.exerciseID), detail: "Set \(next.done.count + 1) of \(next.sets)",
                    exerciseID: next.exerciseID, tokens: tk)
        }
        Spacer(minLength: 0)
        AccentButton(title: "Skip rest", tokens: tk) {
            if pausedAt != nil { togglePause() }
            workout.skipRest()
            SoundPlayer.shared.play(.change, activityID: plan.entry.id)
        }
        pauseAndEnd(tk)
    }

    // MARK: Logic glue

    private func name(_ id: String) -> String { library?.exercise(id: id)?.name ?? id }

    /// Start the next set from what was just done, or the rep range's low end.
    private func prefill() {
        if let item = workout.current {
            entry = Self.start(item, history)
            effort = nil
        }
    }

    private func finish() {
        let now = Date()
        session.finish(at: now)
        heart = HeartRate.shared.finish() ?? heart
        let saved = history.record(session, at: now, id: recordID, heart: heart, strength: workout.logged)
        if saved { history.clearCheckpoint() }
        if saved { summary = session.elapsed(at: now) } else { dismiss() }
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
                    withTokens { ExerciseRow(exercise: e, tokens: $0) }
                }
                .buttonStyle(.plain)
            }
            .searchable(text: $query)
            .navigationTitle("Add")
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
        }
    }
}
