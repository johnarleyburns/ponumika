import HealthKit
import PonumikaCore
import SwiftUI
import WatchKit

/// The iPhone starts an exercise: watchOS opens this app and hands over the workout.
final class WatchDelegate: NSObject, WKApplicationDelegate {
    func handle(_ workoutConfiguration: HKWorkoutConfiguration) {
        WatchWorkout.shared.beginForPhone(workoutConfiguration)
    }

    /// The system wakes the app when background downloads are done.
    private static var waiting: [WKURLSessionRefreshBackgroundTask] = []

    func handle(_ backgroundTasks: Set<WKRefreshBackgroundTask>) {
        for task in backgroundTasks {
            if let downloads = task as? WKURLSessionRefreshBackgroundTask, downloads.sessionIdentifier == WatchDownloads.sessionID {
                Self.waiting.append(downloads)
                _ = WatchDownloads.session // connects to what was downloading
            } else {
                task.setTaskCompletedWithSnapshot(false)
            }
        }
    }

    static func finishDownloads() {
        waiting.forEach { $0.setTaskCompletedWithSnapshot(false) }
        waiting = []
    }
}

/// What the Watch shows while it measures for the iPhone: the heart rate and Stop, and one
/// swipe to the left what the iPhone plays.
struct WatchPhoneHeartView: View {
    var body: some View {
        TabView {
            heart
            NowPlayingView()
        }
        .tabViewStyle(.page)
        .toolbar(.hidden, for: .navigationBar)
    }

    private var heart: some View {
        withTokens { tk in
            TimelineView(.periodic(from: .now, by: 1)) { ctx in
                VStack(spacing: Space.s2) {
                    Text("On iPhone").font(tk.caption).foregroundStyle(.secondary)
                    Spacer(minLength: 0)
                    if let bpm = WatchWorkout.shared.bpm(at: ctx.date) {
                        Text("\(bpm)").font(tk.clock).monospacedDigit().lineLimit(1).minimumScaleFactor(0.5)
                            .accessibilityLabel("Heart rate")
                            .accessibilityValue("\(bpm) beats per minute")
                        if let zone = HeartZones.zone(bpm: bpm, max: WatchWorkout.maxHeartRate) {
                            Text("Z\(zone) \(HeartZones.names[zone - 1])").font(tk.caption).foregroundStyle(.secondary)
                        }
                    } else {
                        Image(systemName: "heart").font(tk.clock).accessibilityLabel("Measuring heart rate")
                    }
                    Spacer(minLength: 0)
                    PrimaryButton(title: "Stop", tokens: tk) { WatchWorkout.shared.stopForPhone() }
                }
            }
        }
    }
}
