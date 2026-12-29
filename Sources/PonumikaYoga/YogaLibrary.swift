import Foundation

/// Free Yoga DB++ (preview): poses, flows and routines, read from the JSON file
/// bundled in this module. Content licence is CC BY-SA 4.0 (original annotations
/// CC BY 4.0); the credit is shown in the app and kept in
/// `YOGA-DB-LICENSE-CONTENT.md`. Nothing is fetched or stored.
public struct YogaPose: Sendable, Equatable, Identifiable, Decodable {
    public let id: String
    public let name: String
    public let sanskrit: String
    public let category: String
    public let description: String
    public let breathCue: String
    public let alignmentCues: [String]
    public let avoidIf: [String]
    public let defaultHoldSeconds: Int

    private enum Root: String, CodingKey { case poseId, source }
    private enum Source: String, CodingKey {
        case name, sanskrit, category, description, breathCue, alignmentCues, avoidIf, defaultHoldSec
    }

    public init(from decoder: Decoder) throws {
        let r = try decoder.container(keyedBy: Root.self)
        let s = try r.nestedContainer(keyedBy: Source.self, forKey: .source)
        id = try r.decode(String.self, forKey: .poseId)
        name = try s.decodeIfPresent(String.self, forKey: .name) ?? id
        sanskrit = try s.decodeIfPresent(String.self, forKey: .sanskrit) ?? ""
        category = try s.decodeIfPresent(String.self, forKey: .category) ?? ""
        description = try s.decodeIfPresent(String.self, forKey: .description) ?? ""
        breathCue = try s.decodeIfPresent(String.self, forKey: .breathCue) ?? ""
        alignmentCues = try s.decodeIfPresent([String].self, forKey: .alignmentCues) ?? []
        avoidIf = try s.decodeIfPresent([String].self, forKey: .avoidIf) ?? []
        defaultHoldSeconds = try s.decodeIfPresent(Int.self, forKey: .defaultHoldSec) ?? 30
    }
}

/// One row of a flow or routine as written in the database.
struct RawStep: Sendable, Decodable {
    let section: String?
    let poseId: String?
    let flowId: String?
    let holdSec: Int?
    let rounds: Int?
    let side: String?
    let cue: String?
}

struct RawFlow: Sendable, Decodable {
    let flowId: String
    let title: String
    let steps: [RawStep]
}

public struct YogaRoutine: Sendable, Equatable, Identifiable {
    public let id: String
    public let title: String
    public let minutes: Int
    public let level: String
    public let note: String
}

/// One pose to hold, in order.
public struct YogaStep: Sendable, Equatable {
    public let section: String
    public let pose: YogaPose
    public let holdSeconds: Int
    /// "left", "right" or "none".
    public let side: String
    public let cue: String
    public let startSecond: Int
    public var endSecond: Int { startSecond + holdSeconds }
}

public struct YogaLibrary: Sendable {
    private let poses: [String: YogaPose]
    private let flows: [String: RawFlow]
    private let routineSteps: [String: [RawStep]]
    public let routines: [YogaRoutine]

    private struct Document: Decodable {
        struct Routine: Decodable {
            struct Evidence: Decodable { let note: String? }
            let routineId: String
            let title: String
            let minutes: Int?
            let level: String?
            let evidence: Evidence?
            let steps: [RawStep]
        }
        let poses: [String: YogaPose]
        let flows: [String: RawFlow]
        let routines: [String: Routine]
    }

    public static let credit = "Pose data from Open Yoga Poses (CC BY-SA 4.0), adapted by Free Yoga DB++ (CC BY-SA 4.0)."

    public init(data: Data) throws {
        let doc = try JSONDecoder().decode(Document.self, from: data)
        poses = doc.poses
        flows = doc.flows
        routineSteps = doc.routines.mapValues(\.steps)
        routines = doc.routines.values
            .map { YogaRoutine(id: $0.routineId, title: $0.title, minutes: $0.minutes ?? 0,
                               level: $0.level ?? "", note: $0.evidence?.note ?? "") }
            .sorted { ($0.minutes, $0.title) < ($1.minutes, $1.title) }
    }

    public static func bundled() throws -> YogaLibrary {
        guard let url = Bundle.module.url(forResource: "free-yoga-db-plusplus.preview", withExtension: "json") else {
            throw CocoaError(.fileNoSuchFile)
        }
        return try YogaLibrary(data: Data(contentsOf: url))
    }

    public var poseCount: Int { poses.count }
    public func pose(id: String) -> YogaPose? { poses[id] }

    /// The routine as a flat, timed list of poses. A flow inside a routine is
    /// written out once per round. Rows that name a pose or flow the database
    /// does not have are skipped rather than guessed at.
    public func steps(forRoutine id: String) -> [YogaStep] {
        guard let raw = routineSteps[id] else { return [] }
        var out: [YogaStep] = []
        var t = 0
        func append(section: String, poseID: String, hold: Int?, side: String?, cue: String?) {
            guard let pose = poses[poseID] else { return }
            let seconds = max(1, hold ?? pose.defaultHoldSeconds)
            out.append(YogaStep(section: section, pose: pose, holdSeconds: seconds, side: side ?? "none",
                                cue: cue ?? "", startSecond: t))
            t += seconds
        }
        for row in raw {
            let section = row.section ?? ""
            if let poseID = row.poseId {
                append(section: section, poseID: poseID, hold: row.holdSec, side: row.side, cue: row.cue)
            } else if let flowID = row.flowId, let flow = flows[flowID] {
                for _ in 0..<max(1, row.rounds ?? 1) {
                    for step in flow.steps {
                        guard let poseID = step.poseId else { continue }
                        append(section: section, poseID: poseID, hold: step.holdSec, side: step.side, cue: step.cue)
                    }
                }
            }
        }
        return out
    }

    public static func totalSeconds(_ steps: [YogaStep]) -> Int { steps.last?.endSecond ?? 0 }

    /// The pose being held at `elapsed`; the last one once time is up.
    public static func step(at elapsed: Int, in steps: [YogaStep]) -> YogaStep? {
        guard !steps.isEmpty else { return nil }
        return steps.last { $0.startSecond <= max(0, elapsed) } ?? steps[0]
    }
}
