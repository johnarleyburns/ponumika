import MapKit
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

/// An outdoor activity: the numbers, then the live map one swipe away. The clock
/// counts up until you press the check. Tap the clock to pause.
struct WatchOutdoorView: View {
    let plan: RunPlan
    let history: HistoryStore
    @State private var session: RunSession
    @State private var recorder: OutdoorRecorder
    @State private var page = 0
    @State private var finished = false
    @State private var kept = true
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
                WatchOutdoorSummary(name: plan.entry.name, seconds: session.elapsed(at: Date()),
                                    track: recorder.track, elevation: recorder.elevation, kept: kept,
                                    unit: unit, tokens: tk) { dismiss() }
            } else {
                TabView(selection: $page) {
                    numbers(tk).tag(0)
                    RouteMap(points: recorder.track.points, live: page == 1, tokens: tk)
                        .overlay(alignment: .bottom) { signalLine(tk) }
                        .accessibilityLabel("Route map")
                        .accessibilityValue(unit.distance(recorder.track.distanceMeters))
                        .tag(1)
                }
                .tabViewStyle(.page)
            }
        }
        .navigationBarBackButtonHidden(true)
        .task(id: finished) {
            guard !finished else { return }
            recorder.start()
            while !Task.isCancelled {
                recorder.checkpoint(session)
                try? await Task.sleep(for: .seconds(2))
            }
        }
    }

    private func numbers(_ tk: Tokens) -> some View {
        TimelineView(.animation(minimumInterval: reduceMotion ? 1 : 1.0 / 15)) { ctx in
            let seconds = session.displaySeconds(at: ctx.date)
            let tip = plan.schedule.current(elapsed: session.elapsed(at: ctx.date))
            VStack(spacing: 0) {
                Button { toggle() } label: {
                    Text(ClockText.text(seconds: seconds))
                        .font(tk.clock).monospacedDigit()
                        .lineLimit(1).minimumScaleFactor(0.5)
                        .opacity(session.state == .paused ? 0.5 : 1)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(session.state == .paused ? "Paused. Tap to resume" : "Tap to pause")
                .accessibilityValue(ClockText.spoken(seconds: seconds))
                .accessibilityAddTraits(.updatesFrequently)
                HStack(spacing: Space.s2) {
                    ActivityFigure(id: plan.entry.figureID, seconds: reduceMotion ? 0 : session.elapsedExact(at: ctx.date))
                        .frame(height: 44)
                    VStack(alignment: .leading, spacing: 0) {
                        Text(unit.distance(recorder.track.distanceMeters)).font(tk.bodyStrong).monospacedDigit()
                        Text(unit.pace(secondsPerKilometer: recorder.currentPace(at: ctx.date)))
                            .font(tk.caption).monospacedDigit()
                        if let e = recorder.elevation { climb(e, tk) }
                    }
                }
                if recorder.signal == .good {
                    Text(tip?.tip.text ?? "")
                        .font(tk.caption)
                        .lineLimit(2)
                        .multilineTextAlignment(.center)
                    if let tip, tip.tip.needsSourceFlag { CautionLine(text: "No source yet", tokens: tk) }
                } else {
                    signalLine(tk)
                }
                Spacer(minLength: 0)
            }
            .sensoryFeedback(.impact, trigger: tip?.tip.text)
        }
        // One firm tap for each finished mile or kilometer.
        .sensoryFeedback(.success, trigger: Int(recorder.track.distanceMeters / unit.meters))
        .safeAreaInset(edge: .bottom) {
            CheckButton(label: "Finish", tokens: tk, fullWidth: true) { finish() }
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
        case .paused:
            session.resume(at: now)
            recorder.resume(at: now)
        case .finished:
            break
        }
    }

    private func finish() {
        session.finish(at: Date())
        kept = recorder.finish(session, history: history)
        finished = true
    }
}

/// After the check: the route, then the totals. Done sits at the end.
private struct WatchOutdoorSummary: View {
    let name: String
    let seconds: Int
    let track: RouteTrack
    let elevation: ElevationChange?
    let kept: Bool
    let unit: DistanceUnit
    let tokens: Tokens
    let done: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.s2) {
                Text(name).font(tokens.title).accessibilityAddTraits(.isHeader)
                if !kept {
                    Text("Under a minute, so it was not saved.").font(tokens.caption).foregroundStyle(.secondary)
                }
                if track.points.count > 1 {
                    RouteMap(points: track.points, live: false, tokens: tokens)
                        .frame(height: 110)
                        .clipShape(RoundedRectangle(cornerRadius: tokens.cardRadius, style: .continuous))
                        .allowsHitTesting(false)
                        .accessibilityLabel("Route map")
                }
                line("Time", ClockText.text(seconds: seconds))
                if track.points.count > 1 {
                    line("Distance", unit.distance(track.distanceMeters))
                    line("Average pace", unit.pace(secondsPerKilometer:
                        OutdoorSummary(track: track).averagePace(seconds: seconds)))
                } else {
                    Text("No GPS position was found.").font(tokens.caption).foregroundStyle(.secondary)
                }
                if let elevation {
                    line("Climb", unit.height(elevation.gain))
                    line("Descent", unit.height(elevation.loss))
                }
                PrimaryButton(title: "Done", tokens: tokens, action: done)
            }
            .padding(.horizontal, Space.s2)
        }
    }

    private func line(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title).font(tokens.caption).foregroundStyle(.secondary)
            Spacer()
            Text(value).font(tokens.bodyStrong).monospacedDigit()
        }
        .accessibilityElement(children: .combine)
    }
}

/// The route on an Apple map. Live, it follows the walk and holds still until the
/// walker nears the edge.
struct RouteMap: View {
    let points: [RoutePoint]
    let live: Bool
    let tokens: Tokens
    @State private var frame: LiveRoute.Frame?
    @State private var position: MapCameraPosition = .userLocation(fallback: .automatic)

    var body: some View {
        let line = LiveRoute.thinned(points)
        Map(position: $position, interactionModes: []) {
            if live { UserAnnotation() }
            if line.count > 1 {
                MapPolyline(coordinates: line.map(Self.coordinate))
                    .stroke(tokens.accent, style: StrokeStyle(lineWidth: 5, lineCap: .round, lineJoin: .round))
            }
            if let start = line.first {
                Annotation("Start", coordinate: Self.coordinate(start)) {
                    Circle().fill(tokens.onGradient).frame(width: 9, height: 9)
                }
                .annotationTitles(.hidden)
            }
        }
        .onAppear { follow() }
        .onChange(of: points.count) { follow() }
    }

    private func follow() {
        guard let next = LiveRoute.frame(around: points, current: frame), next != frame else { return }
        frame = next
        position = .region(MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: next.latitude, longitude: next.longitude),
            span: MKCoordinateSpan(latitudeDelta: next.latitudeSpan, longitudeDelta: next.longitudeSpan)))
    }

    private static func coordinate(_ p: RoutePoint) -> CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: p.lat, longitude: p.lon)
    }
}
