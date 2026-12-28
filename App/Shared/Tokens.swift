import SwiftUI
import PonumikaCore

/// Design tokens for the current size class. One source for every screen
/// (docs/DESIGN_SYSTEM.md); views never hard-code sizes or radii.
struct Tokens {
    let t: DesignTokens

    init(horizontalSizeClass: UserInterfaceSizeClass?) {
        t = DesignTokens.tokens(for: horizontalSizeClass == .regular ? .regular : .compact)
    }

    var title: Font { .system(size: t.title, weight: .bold) }
    /// The run clock: twice the title size, rounded digits.
    var clock: Font { .system(size: t.title * 2, weight: .bold, design: .rounded) }
    var body: Font { .system(size: t.body) }
    var bodyStrong: Font { .system(size: t.body, weight: .semibold) }
    var caption: Font { .system(size: t.caption) }
    var captionStrong: Font { .system(size: t.caption, weight: .semibold) }
    var cardRadius: CGFloat { t.cardRadius }
    var controlRadius: CGFloat { t.controlRadius }
    var ctaHeight: CGFloat { t.ctaHeight }
    var contentWidth: CGFloat? { t.contentWidth.map { CGFloat($0) } }
}

extension View {
    /// Reads the tokens for the current size class.
    func withTokens<Content: View>(@ViewBuilder _ content: @escaping (Tokens) -> Content) -> some View {
        TokenReader(content: content)
    }
}

private struct TokenReader<Content: View>: View {
    @Environment(\.horizontalSizeClass) private var sizeClass
    let content: (Tokens) -> Content

    var body: some View {
        content(Tokens(horizontalSizeClass: sizeClass))
    }
}
