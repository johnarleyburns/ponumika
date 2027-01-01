import Foundation

/// Weight units for strength. Weights are always stored in pounds so history never
/// changes when you switch; only what you see and type changes.
public enum WeightUnit: String, Sendable, CaseIterable, Equatable {
    case lb, kg

    public static let poundsPerKilogram = 2.2046226218

    public var title: String { rawValue }
    public var longName: String { self == .lb ? "pounds" : "kilograms" }
    /// One tap of the stepper: 5 lb or 2.5 kg.
    public var step: Double { self == .lb ? 5 : 2.5 }

    /// Pounds as shown: to the nearest half pound or half kilogram.
    public func display(pounds: Double) -> Double {
        switch self {
        case .lb: return (pounds * 2).rounded() / 2
        case .kg: return (pounds / Self.poundsPerKilogram * 2).rounded() / 2
        }
    }

    public func pounds(fromDisplay value: Double) -> Double {
        switch self {
        case .lb: return value
        case .kg: return value * Self.poundsPerKilogram
        }
    }
}

public extension LoggedSet {
    /// "45 lb × 8 @ RPE 7". No weight: "8 reps". Held for time: "30 s".
    func text(unit: WeightUnit, timed: Bool = false) -> String {
        if timed { return "\(reps) s" }
        let base = weight > 0 ? "\(unit.display(pounds: weight).formatted()) \(unit.title) × \(reps)" : "\(reps) reps"
        return effort.map { "\(base) @ RPE \($0.formatted())" } ?? base
    }
}
