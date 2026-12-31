import AppIntents
import Observation
import PonumikaCore

/// The built-in activities, for Siri, Shortcuts and Spotlight. Raw values are catalog
/// ids (checked by scripts/check-ci-guards.sh).
enum ActivityChoice: String, AppEnum {
    case str
    case run
    case walk
    case cyc
    case row
    case swim
    case ell
    case stairs
    case box
    case dance
    case yoga
    case clean
    case laundry
    case yard
    case cook
    case study
    case read
    case tasks
    case med
    case drive
    case sleep

    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Activity"
    static let caseDisplayRepresentations: [ActivityChoice: DisplayRepresentation] = [
        .str: "Strength",
        .run: "Running",
        .walk: "Walking",
        .cyc: "Cycling",
        .row: "Rowing",
        .swim: "Swimming",
        .ell: "Elliptical",
        .stairs: "Stair Climber",
        .box: "Boxing",
        .dance: "Dance",
        .yoga: "Yoga",
        .clean: "Cleaning",
        .laundry: "Laundry",
        .yard: "Yard Work",
        .cook: "Cooking",
        .study: "Study",
        .read: "Reading",
        .tasks: "Tasks",
        .med: "Meditation",
        .drive: "Driving",
        .sleep: "Sleep"
    ]
}

/// "Start Walking in Ponumika": opens the app with that activity running.
struct StartActivityIntent: AppIntent {
    static let title: LocalizedStringResource = "Start an activity"
    static let description = IntentDescription("Opens Ponumika and starts the activity you choose.")
    static let openAppWhenRun = true

    @Parameter(title: "Activity") var activity: ActivityChoice

    static var parameterSummary: some ParameterSummary { Summary("Start \(\.$activity)") }

    @MainActor func perform() async throws -> some IntentResult {
        LaunchRequest.shared.activityID = activity.rawValue
        return .result()
    }
}

struct PonumikaShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(intent: StartActivityIntent(),
                    phrases: ["Start \(\.$activity) in \(.applicationName)",
                              "Start my \(\.$activity) in \(.applicationName)",
                              "Start an activity in \(.applicationName)"],
                    shortTitle: "Start an activity", systemImageName: "play.fill")
    }
}

/// What a shortcut asked for, until the app opens it.
@MainActor @Observable
final class LaunchRequest {
    static let shared = LaunchRequest()
    var activityID: String?

    var plan: RunPlan? {
        activityID.flatMap(ActivityCatalog.entry(id:)).map { RunPlan(entry: $0) }
    }
}
