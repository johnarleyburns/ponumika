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
        #expect(all.filter { !$0.tip.needsSourceFlag }.count == 35)
    }

    @Test func tipsWithoutASourceStayFlaggedNeverInvented() {
        // Dance was added after the sources were written: all four stay flagged.
        let dance = TipLibrary.tips(for: "dance")
        #expect(dance.count == 4)
        #expect(dance.allSatisfy { $0.tip.needsSourceFlag })
        // Strength set tips carry the ACSM position stand.
        let str = TipLibrary.tips(for: "str")
        #expect(str[1].tip.source?.title.hasPrefix("ACSM") == true)
        #expect(str[0].tip.needsSourceFlag)
    }

    @Test func everySourceHasATitleAndAnyLinkIsHttps() {
        #expect(TipLibrary.sources.count == 34)
        for (key, s) in TipLibrary.sources {
            #expect(!s.title.isEmpty, "\(key)")
            if let url = s.url { #expect(url.scheme == "https", "\(key)") }
        }
    }

    @Test func unknownActivityHasNoTips() {
        #expect(TipLibrary.tips(for: "nope").isEmpty)
    }
}
