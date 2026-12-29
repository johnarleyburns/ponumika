import Foundation

/// The reps or weight box that the − and + buttons and the Digital Crown change.
public enum SetField: Sendable, Equatable, CaseIterable { case reps, weight }

/// Reps and weight being entered for the next set. Pure: the Watch crown, the
/// Watch − and + buttons and the phone steppers all go through here, so they
/// agree (docs/DESIGN_SYSTEM.md, Watch rules).
public struct SetEntry: Sendable, Equatable {
    public var reps: Int
    public var weight: Double
    public var focus: SetField = .reps
    public let useMetric: Bool

    public init(reps: Int = 8, weight: Double = 0, useMetric: Bool = false) {
        self.reps = max(0, reps)
        self.weight = max(0, weight)
        self.useMetric = useMetric
    }

    /// The − and + buttons: reps move by 1, weight by 5 lb (2.5 kg).
    public var buttonStep: Double {
        switch focus {
        case .reps: return 1
        case .weight: return useMetric ? 2.5 : 5
        }
    }

    /// The crown: reps move by 1, weight is fine-tuned by 0.5.
    public var crownStep: Double {
        switch focus {
        case .reps: return 1
        case .weight: return 0.5
        }
    }

    /// Nudge the focused box by `steps` button presses (negative = −).
    public mutating func press(_ steps: Int) { apply(Double(steps) * buttonStep) }

    /// Turn the crown by `detents` (negative = down).
    public mutating func turnCrown(_ detents: Int) { apply(Double(detents) * crownStep) }

    private mutating func apply(_ delta: Double) {
        switch focus {
        case .reps: reps = max(0, reps + Int(delta.rounded()))
        case .weight: weight = max(0, (weight + delta) * 2).rounded() / 2
        }
    }

    public mutating func toggleFocus() { focus = focus == .reps ? .weight : .reps }

    /// Start the next set from the last one logged, or from the low end of the
    /// range with the weight carried over.
    public static func next(after last: LoggedSet?, rangeLow: Int, carriedWeight: Double, useMetric: Bool = false) -> SetEntry {
        SetEntry(reps: last?.reps ?? rangeLow, weight: last?.weight ?? carriedWeight, useMetric: useMetric)
    }
}
