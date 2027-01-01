import SwiftUI
import PonumikaCore

/// Design tokens for the current size class, Dynamic Type setting, appearance and
/// Increase Contrast. One source for every screen (docs/DESIGN_SYSTEM.md): views
/// never hard-code sizes, radii or colours.
struct Tokens {
    let t: DesignTokens
    /// Dynamic Type multiplier: 1 at the default size, larger for bigger text.
    let scale: CGFloat
    let dark: Bool
    let highContrast: Bool

    init(_ sizeClass: SizeClass, scale: CGFloat = 1, dark: Bool = false, highContrast: Bool = false) {
        t = DesignTokens.tokens(for: sizeClass)
        self.scale = scale
        self.dark = dark
        self.highContrast = highContrast
    }

    private func scaled(_ v: Double) -> CGFloat { CGFloat(v) * scale }

    // Type. Sizes come from the design tokens and follow Dynamic Type.
    var title: Font { .system(size: scaled(t.title), weight: .bold) }
    /// The run clock: twice the title size, rounded digits.
    var clock: Font { .system(size: scaled(t.title * 2), weight: .bold, design: .rounded) }
    var body: Font { .system(size: scaled(t.body)) }
    var bodyStrong: Font { .system(size: scaled(t.body), weight: .semibold) }
    var caption: Font { .system(size: scaled(t.caption)) }
    var captionStrong: Font { .system(size: scaled(t.caption), weight: .semibold) }

    // Shape and size. Heights are minimums and grow with the text.
    var cardRadius: CGFloat { t.cardRadius }
    var controlRadius: CGFloat { t.controlRadius }
    // They grow only as far as one line of the larger text needs, so large text does
    // not blow up the gaps between things.
    var ctaHeight: CGFloat { max(CGFloat(t.ctaHeight), scaled(t.body) * 1.3 + 20) }
    var compactHeight: CGFloat { max(CGFloat(t.compactHeight), scaled(t.caption) * 1.3 + 14) }
    /// Smallest touch target (44 pt on phone and iPad, the control height on the Watch).
    var tapTarget: CGFloat { max(CGFloat(t.controlHeight), scaled(t.body) * 1.3 + 10) }
    var contentWidth: CGFloat? { t.contentWidth.map { CGFloat($0) } }

    // Colour roles (docs/DESIGN_SYSTEM.md). Contrast is verified in PaletteTests.
    var accent: Color { Color(hex: Palette.hex(.accent, dark: dark, highContrast: highContrast)) }
    /// The prototype's muscle map colours.
    var musclePrimary: Color { Color(hex: "#ff5a36") }
    var muscleSecondary: Color { Color(hex: "#ffc247") }
    var good: Color { Color(hex: Palette.hex(.good, dark: dark, highContrast: highContrast)) }
    var caution: Color { Color(hex: Palette.hex(.caution, dark: dark, highContrast: highContrast)) }
    /// Text on an activity background.
    var onGradient: Color { .white }
    var onGradientSecondary: Color { Color.white.opacity(Legibility.secondaryAlpha) }
    var cautionOnGradient: Color { Color(hex: Palette.cautionOnGradient) }

    /// The activity's own colours, untouched: only behind a figure, never behind words.
    func scene(for entry: CatalogEntry) -> LinearGradient {
        LinearGradient(colors: [Color(hex: entry.gradient.top), Color(hex: entry.gradient.bottom)],
                       startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    /// A card with the figure above and words below.
    func hero(for entry: CatalogEntry) -> LinearGradient {
        let stops = Legibility.heroStops(top: entry.gradient.top, bottom: entry.gradient.bottom)
        return LinearGradient(stops: stops.map { .init(color: Color(hex: $0.hex), location: $0.location) },
                              startPoint: .top, endPoint: .bottom)
    }

    /// The activity's colour as a word on a white button.
    func inkOnWhite(for entry: CatalogEntry) -> Color { Color(hex: Legibility.readable(entry.gradient.top)) }

    /// The activity's own gradient, darkened only where white text would not be readable.
    func gradient(for entry: CatalogEntry) -> LinearGradient {
        LinearGradient(colors: [Color(hex: Legibility.readable(entry.gradient.top)),
                                Color(hex: Legibility.readable(entry.gradient.bottom))],
                       startPoint: .top, endPoint: .bottom)
    }
}

extension View {
    /// Reads the tokens for the current device, size class, Dynamic Type and appearance.
    func withTokens<Content: View>(@ViewBuilder _ content: @escaping (Tokens) -> Content) -> some View {
        TokenReader(content: content)
    }
}

#if os(watchOS)
private struct TokenReader<Content: View>: View {
    @ScaledMetric(relativeTo: .body) private var scale: CGFloat = 1
    @Environment(\.colorSchemeContrast) private var contrast
    let content: (Tokens) -> Content

    var body: some View {
        content(Tokens(.watch, scale: scale, dark: true, highContrast: contrast == .increased))
            .tint(Color(hex: Palette.hex(.accent, dark: true, highContrast: contrast == .increased)))
    }
}
#else
private struct TokenReader<Content: View>: View {
    @Environment(\.horizontalSizeClass) private var sizeClass
    @Environment(\.colorScheme) private var scheme
    @Environment(\.colorSchemeContrast) private var contrast
    @ScaledMetric(relativeTo: .body) private var scale: CGFloat = 1
    let content: (Tokens) -> Content

    var body: some View {
        let tokens = Tokens(sizeClass == .regular ? .regular : .compact, scale: scale,
                            dark: scheme == .dark, highContrast: contrast == .increased)
        content(tokens).tint(tokens.accent)
    }
}
#endif
