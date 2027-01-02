import PonumikaCore
import SwiftUI
import WatchKit

/// Every Watch run has the prototype's three places: the controls one swipe to the
/// right, the run itself, and what the coach said one swipe to the left. Nothing in the
/// run page ends the activity, and End always asks.
struct WatchRunPages<Main: View, Extra: View>: View {
    let name: String
    let paused: Bool
    let tokens: Tokens
    let toggle: () -> Void
    let save: () -> Void
    let discard: () -> Void
    @ViewBuilder let main: Main
    /// More pages; give each a tag from 2 to 8.
    @ViewBuilder let extra: Extra
    @State private var page = 1
    @State private var ending = false

    var body: some View {
        TabView(selection: $page) {
            controls.tag(0)
            main.tag(1)
            extra
            // Apple's own page: what plays on the Watch or on the iPhone. Nothing may be added to it.
            NowPlayingView().tag(9)
        }
        .tabViewStyle(.page)
        .onAppear { WatchListen.shared.startForActivity() }
        .onDisappear { WatchListen.shared.endForActivity() }
        .navigationBarBackButtonHidden(true)
        .confirmationDialog("End \(name)?", isPresented: $ending, titleVisibility: .visible) {
            Button("Save", action: save)
            Button("Discard", role: .destructive, action: discard)
            Button("Keep going", role: .cancel) { page = 1 }
        }
    }

    private var controls: some View {
        HStack(spacing: Space.s2) {
            control("xmark", "End", Color(hex: HeartZones.colors[4])) { ending = true }
            control(paused ? "play.fill" : "pause.fill", paused ? "Resume" : "Pause", tokens.caution) {
                toggle()
                page = 1
            }
        }
        .padding(.horizontal, Space.s1)
    }

    private func control(_ symbol: String, _ title: String, _ color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: Space.s1) {
                Image(systemName: symbol).font(tokens.title)
                Text(title).font(tokens.caption)
            }
            .foregroundStyle(color)
            .frame(maxWidth: .infinity, minHeight: 84)
            .background(color.opacity(0.22), in: RoundedRectangle(cornerRadius: tokens.cardRadius, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

/// The run page: the figure on its colour with a word in the corner, the time, a bar,
/// what is left, heart rate and energy.
struct WatchMetrics: View {
    let entry: CatalogEntry
    let label: String
    let clock: String
    let spoken: String
    /// 0 to 1, or nil when there is no end.
    let progress: Double?
    let line: String
    let seconds: Double
    let paused: Bool
    let now: Date
    let tokens: Tokens
    /// A tip that has just arrived covers the figure for a few seconds.
    var tip: String?
    @AppStorage("run.cartoon") private var cartoon = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: Space.s1) {
            scene
            Text(clock)
                .font(tokens.clock).monospacedDigit()
                .lineLimit(1).minimumScaleFactor(0.5)
                .opacity(paused ? 0.5 : 1)
                .accessibilityLabel("Time")
                .accessibilityValue(spoken)
                .accessibilityAddTraits(.updatesFrequently)
            if let progress {
                GeometryReader { g in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color.secondary.opacity(0.25))
                        Capsule().fill(tokens.accent).frame(width: max(5, g.size.width * min(1, max(0, progress))))
                    }
                }
                .frame(height: 5)
                .accessibilityHidden(true)
            }
            Text(paused ? "Paused" : line).font(tokens.caption).foregroundStyle(.secondary)
                .lineLimit(1).minimumScaleFactor(0.7)
            HStack {
                HeartRateLine(now: now, tokens: tokens)
                Spacer(minLength: 0)
                if let energy = WatchWorkout.shared.energy {
                    Text("\(energy) kcal").font(tokens.caption).monospacedDigit()
                }
            }
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .padding(.horizontal, Space.s1)
    }

    private var scene: some View {
        ActivityFigure(id: entry.figureID, seconds: reduceMotion || !cartoon || paused ? 0 : seconds)
            .frame(maxWidth: .infinity, minHeight: 44, maxHeight: 120)
            .background(tokens.scene(for: entry))
            .overlay(alignment: .topLeading) {
                Text(label.uppercased()).font(tokens.captionStrong)
                    .foregroundStyle(tokens.onGradient)
                    .padding(.horizontal, Space.s2).padding(.vertical, Space.s1)
                    .background(.black.opacity(0.35), in: Capsule())
                    .padding(Space.s1)
                    .accessibilityAddTraits(.isHeader)
            }
            .overlay {
                if let tip {
                    Text(tip).font(tokens.caption).multilineTextAlignment(.center)
                        .minimumScaleFactor(0.8)
                        .padding(Space.s2)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(.black.opacity(0.82))
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: tokens.cardRadius, style: .continuous))
    }
}

/// What the coach said last, with its source or the plain statement that it has none.
struct WatchCoachPage: View {
    let tip: TimedTip?
    let tokens: Tokens

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.s2) {
                Text("Coach").font(tokens.captionStrong).foregroundStyle(tokens.accent)
                    .accessibilityAddTraits(.isHeader)
                VStack(alignment: .leading, spacing: Space.s2) {
                    if let tip {
                        Text(tip.tip.text).font(tokens.body)
                        if let source = tip.tip.source {
                            Text(source.title).font(tokens.caption).foregroundStyle(.secondary)
                        } else {
                            CautionLine(text: "No source yet: general guidance", tokens: tokens)
                        }
                    } else {
                        Text("Tips arrive with a tap on the wrist.").font(tokens.body)
                    }
                }
                .padding(Space.s3)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.secondary.opacity(0.2),
                            in: RoundedRectangle(cornerRadius: tokens.controlRadius, style: .continuous))
            }
            .padding(.horizontal, Space.s1)
        }
    }
}

/// A ring that empties, with its seconds inside.
struct CountdownRing: View {
    let left: Int
    let total: Int
    let color: Color
    let tokens: Tokens
    var size: CGFloat = 76

    var body: some View {
        ZStack {
            Circle().stroke(Color.secondary.opacity(0.25), lineWidth: 6)
            Circle().trim(from: 0, to: min(1, max(0, CGFloat(left) / CGFloat(max(1, total)))))
                .stroke(color, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Text(ClockText.text(seconds: left)).font(tokens.title).monospacedDigit()
                .lineLimit(1).minimumScaleFactor(0.6)
                .padding(Space.s2)
        }
        .frame(width: size, height: size)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Time left")
        .accessibilityValue(ClockText.spoken(seconds: left))
        .accessibilityAddTraits(.updatesFrequently)
    }
}

/// After a run: a check, what it was, the numbers, Done.
struct WatchSummary<Extra: View>: View {
    let name: String
    let seconds: Int
    let kept: Bool
    let tokens: Tokens
    let done: () -> Void
    @ViewBuilder let extra: Extra

    var body: some View {
        ScrollView {
            VStack(spacing: Space.s2) {
                Image(systemName: "checkmark").font(tokens.title)
                    .foregroundStyle(tokens.onGradient)
                    .frame(width: 48, height: 48)
                    .background(tokens.good, in: Circle())
                    .accessibilityHidden(true)
                Text("\(name) done").font(tokens.bodyStrong).multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)
                if !kept {
                    Text("Under a minute, so it was not saved.").font(tokens.caption).foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                extra
                WatchFact("Time", ClockText.text(seconds: seconds), tokens)
                if let energy = WatchWorkout.shared.energy { WatchFact("Active kcal", "\(energy)", tokens) }
                if let heart = WatchWorkout.shared.heart {
                    WatchFact("Average heart rate", "\(heart.average)", tokens)
                    WatchFact("Highest", "\(heart.highest)", tokens)
                    if let zones = heart.zones, zones.reduce(0, +) > 0 { ZoneBar(seconds: zones) }
                }
                PrimaryButton(title: "Done", tokens: tokens, action: done)
            }
            .padding(.horizontal, Space.s2)
        }
        .navigationBarBackButtonHidden(true)
    }
}

struct WatchFact: View {
    let title: String
    let value: String
    let tokens: Tokens

    init(_ title: String, _ value: String, _ tokens: Tokens) {
        self.title = title; self.value = value; self.tokens = tokens
    }

    var body: some View {
        HStack {
            Text(title).font(tokens.caption).foregroundStyle(.secondary)
            Spacer()
            Text(value).font(tokens.bodyStrong).monospacedDigit()
        }
        .padding(.horizontal, Space.s3)
        .frame(minHeight: tokens.compactHeight)
        .background(Color.secondary.opacity(0.2),
                    in: RoundedRectangle(cornerRadius: tokens.controlRadius, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

/// Time in each zone, as shares of one bar.
struct ZoneBar: View {
    let seconds: [Int]

    var body: some View {
        let total = CGFloat(max(1, seconds.reduce(0, +)))
        GeometryReader { g in
            HStack(spacing: 2) {
                ForEach(Array(seconds.enumerated()), id: \.offset) { i, s in
                    if s > 0, i < HeartZones.colors.count {
                        Capsule().fill(Color(hex: HeartZones.colors[i]))
                            .frame(width: max(3, (g.size.width - 8) * CGFloat(s) / total))
                    }
                }
            }
        }
        .frame(height: 6)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Heart rate zones")
        .accessibilityValue(seconds.enumerated().filter { $0.element > 0 }
            .map { "zone \($0.offset + 1), \(ClockText.spoken(seconds: $0.element))" }.joined(separator: "; "))
    }
}

/// Shows a new tip over the figure for a few seconds, then lets go of it.
struct TipFlash {
    private var text: String?
    private var since = Date.distantPast

    mutating func show(_ new: String?, at now: Date) {
        text = new
        since = now
    }

    func visible(at now: Date) -> String? { now.timeIntervalSince(since) < 7 ? text : nil }
}
