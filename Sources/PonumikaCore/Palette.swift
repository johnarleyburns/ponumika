import Foundation

/// Colour roles that are not taken from the system: the accent, the "good"
/// (done) fill and the caution text. Every pair is checked in `PaletteTests`
/// against WCAG 2.2 contrast. Light, dark and Increase Contrast are all defined.
public enum PaletteRole: Sendable, CaseIterable {
    /// Brand teal: links, selection, tint. Used as text on system backgrounds.
    case accent
    /// Fill of the "done" check; always carries a white glyph.
    case good
    /// Warning text (for example "No source yet").
    case caution
}

public enum Palette {
    /// sRGB hex for a role in an appearance. `highContrast` is Increase Contrast.
    public static func hex(_ role: PaletteRole, dark: Bool, highContrast: Bool) -> String {
        switch (role, dark, highContrast) {
        case (.accent, false, false): return "#0a7567"
        case (.accent, false, true): return "#05544a"
        case (.accent, true, false): return "#35e4d4"
        case (.accent, true, true): return "#7ff3e8"
        case (.good, _, false): return "#1b7f3b"
        case (.good, _, true): return "#136b2d"
        case (.caution, false, false): return "#8a4b00"
        case (.caution, false, true): return "#6b3a00"
        case (.caution, true, false): return "#ffb84d"
        case (.caution, true, true): return "#ffd27a"
        }
    }

    /// Caution text on an activity gradient (always dark after `Legibility`).
    public static let cautionOnGradient = "#ffe2a6"

    /// The system backgrounds text sits on in an appearance (primary and grouped).
    public static func systemBackgrounds(dark: Bool) -> [String] {
        dark ? ["#000000", "#1c1c1e"] : ["#ffffff", "#f2f2f7"]
    }
}

/// WCAG relative luminance and contrast ratio on sRGB hex strings.
public enum Contrast {
    static func channels(_ hex: String) -> (Double, Double, Double)? {
        let digits = hex.hasPrefix("#") ? String(hex.dropFirst()) : hex
        guard digits.count == 6, let v = UInt32(digits, radix: 16) else { return nil }
        return (Double((v >> 16) & 0xFF), Double((v >> 8) & 0xFF), Double(v & 0xFF))
    }

    static func luminance(_ r: Double, _ g: Double, _ b: Double) -> Double {
        func lin(_ c: Double) -> Double {
            let s = c / 255
            return s <= 0.04045 ? s / 12.92 : pow((s + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * lin(r) + 0.7152 * lin(g) + 0.0722 * lin(b)
    }

    /// A malformed colour counts as black, so a bad value fails loudly in tests.
    public static func ratio(_ a: String, _ b: String) -> Double {
        let ca = channels(a) ?? (0, 0, 0)
        let cb = channels(b) ?? (0, 0, 0)
        let la = luminance(ca.0, ca.1, ca.2)
        let lb = luminance(cb.0, cb.1, cb.2)
        return (max(la, lb) + 0.05) / (min(la, lb) + 0.05)
    }
}

/// Activity backgrounds are content (their gradients come from the catalog and
/// the prototype), but white text must stay readable on them. `readable` darkens
/// a stop toward black only as far as needed so that white text and 80 % white
/// secondary text both reach 4.5:1. Stops that already pass are untouched.
public enum Legibility {
    public static let minimum = 4.5
    public static let secondaryAlpha = 0.8

    /// Contrast of 80 %-white text over `background`.
    public static func secondaryRatio(on background: String) -> Double {
        guard let c = Contrast.channels(background) else { return 1 }
        let a = secondaryAlpha
        let r = Int((a * 255 + (1 - a) * c.0).rounded())
        let g = Int((a * 255 + (1 - a) * c.1).rounded())
        let b = Int((a * 255 + (1 - a) * c.2).rounded())
        let blended = String(format: "#%02x%02x%02x", r, g, b)
        return Contrast.ratio(blended, background)
    }

    private static func passes(_ hex: String) -> Bool {
        Contrast.ratio("#ffffff", hex) >= minimum && secondaryRatio(on: hex) >= minimum
    }

    /// A point between two colours, `amount` of the way to the second.
    public static func mix(_ a: String, _ b: String, _ amount: Double) -> String {
        guard let x = Contrast.channels(a), let y = Contrast.channels(b) else { return a }
        func at(_ p: Double, _ q: Double) -> Int { Int((p + (q - p) * amount).rounded()) }
        return String(format: "#%02x%02x%02x", at(x.0, y.0), at(x.1, y.1), at(x.2, y.2))
    }

    /// Where a hero card's words begin, from its top.
    public static let heroTextStart = 0.55

    /// A hero card: the activity's own colour behind the figure, as in the prototype,
    /// and readable colours from where the words begin.
    public static func heroStops(top: String, bottom: String) -> [(hex: String, location: Double)] {
        [(top, 0), (readable(mix(top, bottom, heroTextStart)), heroTextStart), (readable(bottom), 1)]
    }

    public static func readable(_ hex: String) -> String {
        guard let c = Contrast.channels(hex) else { return hex }
        if passes(hex) { return hex }
        var keep = 0.98
        while keep > 0 {
            let out = String(format: "#%02x%02x%02x",
                             Int((c.0 * keep).rounded()), Int((c.1 * keep).rounded()), Int((c.2 * keep).rounded()))
            if passes(out) { return out }
            keep -= 0.02
        }
        return "#000000"
    }
}
