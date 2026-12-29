import Foundation

/// Ponumika design tokens: the single source for iPhone, iPad and Apple Watch.
/// Mirrors prototype/site/system.css (phone, iPad) and prototype/site/watch.css (watch);
/// docs/DESIGN_SYSTEM.md is the human-readable version. Values are points.
public enum SizeClass: Sendable, CaseIterable {
    case compact   // iPhone
    case regular   // iPad
    case watch     // Apple Watch 41 mm (40/45 scale the layout, not the tokens)
}

public struct DesignTokens: Sendable, Equatable {
    public let title: Double
    public let body: Double
    public let caption: Double
    public let controlRadius: Double
    public let cardRadius: Double
    public let compactHeight: Double
    public let controlHeight: Double
    public let ctaHeight: Double
    /// Maximum readable content width; nil means full width.
    public let contentWidth: Double?

    public static func tokens(for sizeClass: SizeClass) -> DesignTokens {
        switch sizeClass {
        case .compact:
            return DesignTokens(title: 28, body: 17, caption: 13, controlRadius: 12, cardRadius: 20,
                                compactHeight: 44, controlHeight: 52, ctaHeight: 56, contentWidth: 520)
        case .regular:
            return DesignTokens(title: 34, body: 17, caption: 13, controlRadius: 12, cardRadius: 20,
                                compactHeight: 44, controlHeight: 52, ctaHeight: 56, contentWidth: 880)
        case .watch:
            return DesignTokens(title: 20, body: 15, caption: 12, controlRadius: 12, cardRadius: 20,
                                compactHeight: 32, controlHeight: 40, ctaHeight: 40, contentWidth: nil)
        }
    }
}

/// 4-pt spacing scale shared by all size classes.
public enum Space {
    public static let s1 = 4.0, s2 = 8.0, s3 = 12.0, s4 = 16.0, s5 = 24.0, s6 = 32.0
    public static let minTapTarget = 44.0
}

/// Motion: 180 ms ease-out; callers must skip it under Reduce Motion.
public enum Motion {
    public static let duration = 0.18
    public static let pressScale = 0.985
}
