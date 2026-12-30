import Foundation
import Testing
@testable import PonumikaCore

@Suite struct TipLibraryTests {
    @Test func everyActivityHasTipsInTimeOrder() {
        for e in ActivityCatalog.all {
            let tips = TipLibrary.tips(for: e.id)
            #expect(!tips.isEmpty, "\(e.id)")
            #expect(tips.map(\.fraction) == tips.map(\.fraction).sorted(), "\(e.id)")
            #expect(tips.allSatisfy { $0.fraction >= 0 && $0.fraction <= 1 }, "\(e.id)")
            #expect(tips.allSatisfy { !$0.tip.text.isEmpty }, "\(e.id)")
        }
    }

    @Test func theLibraryHoldsTheWholePrototype() {
        let all = ActivityCatalog.all.flatMap { TipLibrary.tips(for: $0.id) }
        #expect(all.count == 92)
        #expect(all.filter { !$0.tip.needsSourceFlag }.count == 69)
    }

    @Test func tipsWithoutASourceStayFlaggedNeverInvented() {
        // Dance tips carry a source found and checked online (music in exercise, dance vs
        // other exercise, the talk test, ACSM warm-up and cool-down); a tip with no honest
        // source, such as the boxing hands-up cue, stays flagged.
        let dance = TipLibrary.tips(for: "dance")
        #expect(dance.count == 4)
        #expect(dance.allSatisfy { !$0.tip.needsSourceFlag })
        let boxing = TipLibrary.tips(for: "box")
        #expect(boxing[1].tip.needsSourceFlag)
        // The remaining flagged tips are the ones no source supports yet; the cap keeps that list from growing.
        let flagged = ActivityCatalog.all.flatMap { TipLibrary.tips(for: $0.id) }.filter { $0.tip.needsSourceFlag }
        #expect(flagged.count == 23)
        // Strength set tips carry the ACSM position stand.
        let str = TipLibrary.tips(for: "str")
        #expect(str[1].tip.source?.title.hasPrefix("ACSM") == true)
        #expect(!str[0].tip.needsSourceFlag)
    }

    @Test func everySourceHasATitleAndAnyLinkIsHttps() {
        #expect(TipLibrary.sources.count == 51)
        for (key, s) in TipLibrary.sources {
            #expect(!s.title.isEmpty, "\(key)")
            if let url = s.url { #expect(url.scheme == "https", "\(key)") }
        }
    }

    @Test func unknownActivityHasNoTips() {
        #expect(TipLibrary.tips(for: "nope").isEmpty)
    }
}
