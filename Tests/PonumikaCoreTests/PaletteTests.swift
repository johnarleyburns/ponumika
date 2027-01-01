import Testing
@testable import PonumikaCore

@Suite struct PaletteTests {
    @Test func blackOnWhiteIsTwentyOne() {
        let r = Contrast.ratio("#000000", "#ffffff")
        #expect(abs(r - 21) < 0.01)
    }

    @Test func sameColourIsOne() {
        let r = Contrast.ratio("#35e4d4", "#35e4d4")
        #expect(abs(r - 1) < 0.001)
    }

    @Test func badHexIsTreatedAsBlackAndNeverCrashes() {
        let r = Contrast.ratio("nope", "#ffffff")
        #expect(r > 20)
    }

    /// Text-sized roles must reach WCAG AA (4.5:1) on the system backgrounds of
    /// their appearance; high-contrast variants must reach AAA (7:1).
    @Test func accentAndCautionTextMeetContrastOnSystemBackgrounds() {
        for role in [PaletteRole.accent, .caution] {
            for dark in [false, true] {
                for high in [false, true] {
                    let fg = Palette.hex(role, dark: dark, highContrast: high)
                    let floor = high ? 7.0 : 4.5
                    for bg in Palette.systemBackgrounds(dark: dark) {
                        let r = Contrast.ratio(fg, bg)
                        #expect(r >= floor, "\(role) dark=\(dark) high=\(high) on \(bg) is \(r)")
                    }
                }
            }
        }
    }

    /// The green check carries a white glyph: that pair must be AA in every mode.
    @Test func goodFillCarriesAWhiteGlyph() {
        for high in [false, true] {
            let fill = Palette.hex(.good, dark: false, highContrast: high)
            #expect(Contrast.ratio("#ffffff", fill) >= 4.5)
            let darkFill = Palette.hex(.good, dark: true, highContrast: high)
            #expect(Contrast.ratio("#ffffff", darkFill) >= 4.5)
        }
    }

    @Test func readableKeepsStopsThatAlreadyPass() {
        #expect(Legibility.readable("#07151d") == "#07151d")
    }

    @Test func readableDarkensLightStopsOnlyAsMuchAsNeeded() {
        let light = "#8fd7ff"
        let out = Legibility.readable(light)
        #expect(out != light)
        #expect(Contrast.ratio("#ffffff", out) >= 4.5)
        #expect(Legibility.secondaryRatio(on: out) >= 4.5)
    }

    @Test func readableIsIdempotent() {
        let once = Legibility.readable("#ff8a5c")
        #expect(Legibility.readable(once) == once)
    }

    /// Every activity background, after the legibility pass, carries white
    /// primary text, 80 %-white secondary text, and the amber caution line.
    @Test func everyActivityGradientIsLegibleAtBothEnds() {
        for entry in ActivityCatalog.all {
            for stop in [entry.gradient.top, entry.gradient.bottom] {
                let bg = Legibility.readable(stop)
                #expect(Contrast.ratio("#ffffff", bg) >= 4.5, "\(entry.id) white on \(bg)")
                #expect(Legibility.secondaryRatio(on: bg) >= 4.5, "\(entry.id) secondary on \(bg)")
                let amber = Palette.cautionOnGradient
                #expect(Contrast.ratio(amber, bg) >= 4.5, "\(entry.id) caution on \(bg)")
            }
        }
    }

    @Test func malformedHexIsReturnedUnchanged() {
        #expect(Legibility.readable("zzz") == "zzz")
    }

    @Test func heroWordsAreReadableAndTheTopKeepsItsColour() {
        for entry in ActivityCatalog.all {
            let stops = Legibility.heroStops(top: entry.gradient.top, bottom: entry.gradient.bottom)
            #expect(stops.first?.hex == entry.gradient.top)
            for stop in stops.dropFirst() {
                #expect(Contrast.ratio("#ffffff", stop.hex) >= 4.5, "\(entry.id)")
                #expect(Legibility.secondaryRatio(on: stop.hex) >= 4.5, "\(entry.id)")
            }
        }
        #expect(Legibility.mix("#000000", "#ffffff", 0.5) == "#808080")
    }
}
