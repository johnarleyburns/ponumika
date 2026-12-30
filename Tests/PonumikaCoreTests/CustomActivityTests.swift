import Foundation
import Testing
@testable import PonumikaCore

@Suite struct CustomActivityTests {
    @Test func aValidActivityBorrowsTheSceneAndHasNoTips() throws {
        let judo = try #require(CustomActivity.make(id: "c_1", name: "  Judo ", category: .exercise,
                                                    minutes: 60, openEnded: false, figureID: "box"))
        #expect(judo.name == "Judo")
        let entry = judo.entry
        #expect(entry.id == "c_1")
        #expect(entry.figureID == "box")
        #expect(entry.gradient == ActivityCatalog.entry(id: "box")?.gradient)
        let plan = RunPlan(entry: entry, minutes: judo.minutes)
        #expect(plan.duration == .fixed(seconds: 3600))
        #expect(plan.schedule.tips.isEmpty)
    }

    @Test func badInputIsRefused() {
        #expect(CustomActivity.make(id: "a", name: "   ", category: .home, minutes: 30, openEnded: false, figureID: "yoga") == nil)
        #expect(CustomActivity.make(id: "a", name: "Tai chi", category: .home, minutes: 30, openEnded: false, figureID: "nope") == nil)
        #expect(CustomActivity.make(id: "a", name: String(repeating: "x", count: 41), category: .home,
                                    minutes: 30, openEnded: false, figureID: "yoga") == nil)
    }

    @Test func lengthIsClamped() {
        #expect(CustomActivity.make(id: "a", name: "A", category: .focus, minutes: 0, openEnded: false, figureID: "read")?.minutes == 1)
        #expect(CustomActivity.make(id: "a", name: "A", category: .focus, minutes: 9999, openEnded: false, figureID: "read")?.minutes == 600)
    }

    @Test func roundTripsThroughJSON() throws {
        let a = try #require(CustomActivity.make(id: "c_2", name: "Painting class", category: .focus,
                                                 minutes: 90, openEnded: true, figureID: "read"))
        let back = try JSONDecoder().decode(CustomActivity.self, from: JSONEncoder().encode(a))
        #expect(back == a)
    }
}
