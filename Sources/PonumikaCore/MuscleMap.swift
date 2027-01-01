/// Which muscles to colour on the front and back body drawings, as in the prototype.
public struct MuscleMap: Equatable, Sendable {
    public enum Side: String, CaseIterable, Sendable { case front, back }
    public enum Role: Equatable, Sendable { case primary, secondary }

    public struct Layer: Equatable, Sendable, Identifiable {
        public let muscle: String
        public let role: Role
        public var id: String { muscle }
    }

    public let primary: [String]
    /// Muscles that help. One that is already primary is left out.
    public let secondary: [String]

    public init(primary: [String], secondary: [String]) {
        self.primary = primary
        self.secondary = secondary.filter { !primary.contains($0) }
    }

    /// The muscles drawn on each side, by the exercise database's names.
    public static func drawn(_ side: Side) -> [String] {
        switch side {
        case .front:
            return ["abdominals", "abductors", "adductors", "biceps", "calves", "chest", "forearms", "hip_flexors",
                    "neck", "quadriceps", "shoulders", "tibialis", "traps", "triceps"]
        case .back:
            return ["abdominals", "abductors", "adductors", "calves", "forearms", "glutes", "hamstrings", "lats",
                    "lower_back", "middle_back", "neck", "quadriceps", "rotator_cuff", "shoulders", "traps", "triceps"]
        }
    }

    /// Small muscles take the colour of their neighbour when the exercise does not name them.
    private static let neighbour = ["neck": "traps", "tibialis": "calves", "rotator_cuff": "middle_back",
                                    "hip_flexors": "adductors"]

    private func role(_ muscle: String) -> Role? {
        if primary.contains(muscle) { return .primary }
        if secondary.contains(muscle) { return .secondary }
        return nil
    }

    public func layers(_ side: Side) -> [Layer] {
        Self.drawn(side).compactMap { m in
            guard let r = role(m) ?? Self.neighbour[m].flatMap(role) else { return nil }
            return Layer(muscle: m, role: r)
        }
    }

    /// "lower_back" as people write it.
    public static func name(_ muscle: String) -> String {
        muscle.split(separator: "_").joined(separator: " ")
    }

    /// "quadriceps, glutes", or "none".
    public static func list(_ muscles: [String]) -> String {
        muscles.isEmpty ? "none" : muscles.map(name).joined(separator: ", ")
    }

    public var spoken: String {
        "Muscles worked. Primary: \(Self.list(primary)). Secondary: \(Self.list(secondary))."
    }
}
