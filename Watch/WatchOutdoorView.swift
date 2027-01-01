import PonumikaCore
import SwiftUI

/// Walking, running and cycling ask one thing first: outdoors (GPS, map, climb) or
/// indoors (the plain timer).
struct WatchOutdoorFlow: View {
    let plan: RunPlan
    let history: HistoryStore
    @State private var place: Place?
    @Environment(\.dismiss) private var dismiss

    enum Place { case outdoor, indoor }

    var body: some View {
        switch place {
        case .outdoor:
            WatchOutdoorView(plan: RunPlan(entry: plan.entry, openEnded: true), history: history)
        case .indoor:
            WatchRunView(plan: plan, history: history)
        case nil:
            withTokens { tk in
                ScrollView {
                    VStack(spacing: Space.s2) {
                        ActivityFigure(id: plan.entry.figureID).frame(height: 64)
                        PrimaryButton(title: "Outdoor", label: "Outdoor \(plan.entry.name), with map", tokens: tk) {
                            place = .outdoor
                        }
                        Button { place = .indoor } label: {
                            Text("Indoor").font(tk.bodyStrong)
                                .frame(maxWidth: .infinity, minHeight: tk.compactHeight)
                        }
                        .buttonStyle(.glass)
                        Button("Back") { dismiss() }
                            .font(tk.body)
                            .frame(minHeight: tk.tapTarget)
                            .buttonStyle(.plain)
                    }
                    .padding(.horizontal, Space.s2)
                }
                .navigationBarBackButtonHidden(true)
            }
        }
    }
}

/// An outdoor activity: controls, the numbers, the live map, the coach. The clock counts
/// up until you end it.
struct WatchOutdoorView: View {
    let plan: RunPlan
    let history: HistoryStore
    @State private var session: RunSession
    @State private var recorder: OutdoorRecorder
    @State private var flash = TipFlash()
    @State private var tip: TimedTip?
    @State private var finished = false
    @State private var kept = true
    @State private var healthAsked = false
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private let unit = DistanceUnit(locale: .current)

    init(plan: RunPlan, history: HistoryStore) {
        self.plan = plan
        self.history = history
        let session = plan.newSession(at: Date())
        _session = State(initialValue: session)
        _recorder = State(initialValue: OutdoorRecorder(entry: plan.entry, startedAt: session.startedAt))
    }

    var body: some View {
        withTokens { tk in
            if finished {
                WatchSummary(name: plan.entry.name, seconds: session.elapsed(at: Date()), kept: kept, tokens: tk,
                             done: { dismiss() }) { totals(tk) }
            } else {
                // Only the numbers redraw quickly; the map redraws when the route grows.
                WatchRunPages(name: plan.entry.name, paused: session.state == .paused, tokens: tk,
                              toggle: toggle, save: finish, discard: discard) {
                    TimelineView(.animation(minimumInterval: reduceMotion ? 1 : 1.0 / 10)) { ctx in
                        numbers(tk, now: ctx.date)
                    }
                } extra: {
                    RouteMap(points: recorder.track.points, live: true, tokens: tk)
                        .overlay(alignment: .bottom) { signalLine(tk) }
                        .accessibilityLabel("Route map")
                        .accessibilityValue(unit.distance(recorder.track.distanceMeters))
                        .tag(2)
                    WatchCoachPage(tip: tip, tokens: tk).tag(3)
                }
                .sensoryFeedback(.impact, trigger: tip?.tip.text)
                // One firm tap for each finished mile or kilometer.
                .sensoryFeedback(.success, trigger: Int(recorder.track.distanceMeters / unit.meters))
            }
        }
        .navigationBarBackButtonHidden(true)
        .task(id: finished) {
            guard !finished else { return }
            recorder.start()
            while !Task.isCancelled {
                recorder.checkpoint(session)
                let current = plan.schedule.current(elapsed: session.elapsed(at: Date()))
                if current != tip {
                    tip = current
                    flash.show(current?.tip.text, at: Date())
                }
                // One question at a time: location first, then Health.
                if !healthAsked, recorder.locationAnswered {
                    healthAsked = true
                    WatchWorkout.shared.begin(plan.entry, outdoor: true)
                    if session.state == .paused { WatchWorkout.shared.pause() }
                }
                try? await Task.sleep(for: .seconds(2))
            }
        }
    }

    private func numbers(_ tk: Tokens, now: Date) -> some View {
        let seconds = session.elapsed(at: now)
        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top) {
                Text(ClockText.text(seconds: seconds))
                    .font(tk.clock).monospacedDigit()
                    .lineLimit(1).minimumScaleFactor(0.5)
                    .opacity(session.state == .paused ? 0.5 : 1)
                    .accessibilityLabel("Time")
                    .accessibilityValue(ClockText.spoken(seconds: seconds))
                    .accessibilityAddTraits(.updatesFrequently)
                Spacer(minLength: 0)
                SceneFigure(entry: plan.entry, seconds: reduceMotion ? 0 : session.elapsedExact(at: now), tokens: tk)
                    .frame(height: 44)
            }
            Text(unit.distance(recorder.track.distanceMeters)).font(tk.title).monospacedDigit()
            Text(unit.pace(secondsPerKilometer: recorder.currentPace(at: now))).font(tk.body).monospacedDigit()
            if let e = recorder.elevation { climb(e, tk) }
            HStack {
                HeartRateLine(now: now, tokens: tk)
                Spacer(minLength: 0)
                if let energy = WatchWorkout.shared.energy { Text("\(energy) kcal").font(tk.caption).monospacedDigit() }
            }
            if session.state == .paused {
                Text("Paused").font(tk.captionStrong)
            } else if recorder.signal != .good {
                signalLine(tk)
            } else if let tip = flash.visible(at: now) {
                Text(tip).font(tk.caption).lineLimit(3).minimumScaleFactor(0.8)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, Space.s1)
    }

    @ViewBuilder private func totals(_ tk: Tokens) -> some View {
        let track = recorder.track
        if track.points.count > 1 {
            RouteMap(points: track.points, live: false, tokens: tk)
                .frame(height: 110)
                .clipShape(RoundedRectangle(cornerRadius: tk.cardRadius, style: .continuous))
                .allowsHitTesting(false)
                .accessibilityLabel("Route map")
            WatchFact("Distance", unit.distance(track.distanceMeters), tk)
            WatchFact("Average pace", unit.pace(secondsPerKilometer:
                OutdoorSummary(track: track).averagePace(seconds: session.elapsed(at: Date()))), tk)
        } else {
            Text("No GPS position was found.").font(tk.caption).foregroundStyle(.secondary)
        }
        if let e = recorder.elevation {
            WatchFact("Climb", unit.height(e.gain), tk)
            WatchFact("Descent", unit.height(e.loss), tk)
        }
    }

    private func climb(_ e: ElevationChange, _ tk: Tokens) -> some View {
        Text("↑ \(unit.height(e.gain))  ↓ \(unit.height(e.loss))")
            .font(tk.caption).monospacedDigit()
            .lineLimit(1).minimumScaleFactor(0.7)
            .accessibilityLabel("Climbed \(unit.height(e.gain)), descended \(unit.height(e.loss))")
    }

    @ViewBuilder private func signalLine(_ tk: Tokens) -> some View {
        switch recorder.signal {
        case .good: EmptyView()
        case .waiting: Text("Waiting for GPS").font(tk.captionStrong)
        case .denied: CautionLine(text: "Location is off for Ponumika. Time only.", tokens: tk)
        }
    }

    private func toggle() {
        let now = Date()
        switch session.state {
        case .running:
            session.pause(at: now)
            recorder.pause()
            WatchWorkout.shared.pause()
        case .paused:
            session.resume(at: now)
            recorder.resume(at: now)
            WatchWorkout.shared.resume()
        case .finished:
            break
        }
    }

    private func finish() {
        guard !finished else { return }
        session.finish(at: Date())
        kept = recorder.finish(session, history: history, heart: WatchWorkout.shared.heart)
        WatchWorkout.shared.finish(save: kept, route: WatchWorkout.locations(recorder.track.points,
                                                                            startedAt: session.startedAt))
        finished = true
    }

    private func discard() {
        recorder.discard()
        WatchWorkout.shared.finish(save: false)
        dismiss()
    }
}
