import Testing
@testable import PonumikaCore

@Suite struct DesignTokensTests {
    @Test func typeScaleHasThreeSizesPerClass() {
        for c in SizeClass.allCases {
            let t = DesignTokens.tokens(for: c)
            #expect(t.title > t.body && t.body > t.caption)
        }
    }

    @Test func phoneAndPadShareControlMetrics() {
        let p = DesignTokens.tokens(for: .compact), i = DesignTokens.tokens(for: .regular)
        #expect(p.controlRadius == i.controlRadius && p.cardRadius == i.cardRadius)
        #expect(p.controlHeight == i.controlHeight && p.ctaHeight == i.ctaHeight)
        #expect(i.title > p.title)
    }

    @Test func phoneControlsMeetMinimumTapTarget() {
        for c in [SizeClass.compact, .regular] {
            #expect(DesignTokens.tokens(for: c).compactHeight >= Space.minTapTarget)
        }
    }
}
