import Testing
@testable import PonumikaCore

@Suite struct ActivityCatalogTests {
    @Test func idsAreUniqueAndThereAreTwentyOne() {
        let ids = ActivityCatalog.all.map(\.id)
        #expect(ids.count == 21)
        #expect(Set(ids).count == ids.count)
    }

    @Test func orderIsFixedUnderFourHeadings() {
        let titles = ActivityCatalog.groups.map { $0.group.title }
        #expect(titles == ["Exercise", "Home", "Focus", "On the go and rest"])
        let ids = ActivityCatalog.groups.map { $0.entries.map(\.id) }
        #expect(ids == [
            ["str", "run", "walk", "cyc", "row", "swim", "ell", "stairs", "box", "dance", "yoga"],
            ["clean", "laundry", "yard", "cook"],
            ["study", "read", "tasks", "med"],
            ["drive", "sleep"]
        ])
    }

    @Test func danceSitsBetweenBoxingAndYoga() {
        let ids = ActivityCatalog.all.map(\.id)
        let dance = ids.firstIndex(of: "dance")
        #expect(dance == ids.firstIndex(of: "box")! + 1)
        #expect(dance == ids.firstIndex(of: "yoga")! - 1)
    }

    @Test func everyEntryHasNameSummaryAndValidGradient() {
        for e in ActivityCatalog.all {
            #expect(!e.name.isEmpty && !e.summary.isEmpty, "\(e.id)")
            for hex in [e.gradient.top, e.gradient.bottom] {
                #expect(hex.count == 7 && hex.hasPrefix("#"), "\(e.id) \(hex)")
                #expect(hex.dropFirst().allSatisfy { $0.isHexDigit }, "\(e.id) \(hex)")
            }
        }
    }

    @Test func lookupByIdAndGroup() {
        #expect(ActivityCatalog.entry(id: "dance")?.name == "Dance")
        #expect(ActivityCatalog.entry(id: "nope") == nil)
        #expect(ActivityCatalog.entries(in: .onTheGoAndRest).map(\.id) == ["drive", "sleep"])
    }

    @Test func drivingIsVoiceOnlyAndRestIsDim() {
        #expect(ActivityCatalog.entry(id: "drive")?.mode == .voice)
        #expect(ActivityCatalog.entry(id: "sleep")?.mode == .dim)
        #expect(ActivityCatalog.entry(id: "str")?.mode == .glance)
    }

    @Test func greetingBreakpointsMatchThePrototype() {
        #expect(Greeting.text(hour: 4) == "Still up?")
        #expect(Greeting.text(hour: 5) == "Good morning.")
        #expect(Greeting.text(hour: 11) == "Good morning.")
        #expect(Greeting.text(hour: 12) == "Good afternoon.")
        #expect(Greeting.text(hour: 16) == "Good afternoon.")
        #expect(Greeting.text(hour: 17) == "Good evening.")
        #expect(Greeting.text(hour: 20) == "Good evening.")
        #expect(Greeting.text(hour: 21) == "Good night.")
        #expect(Greeting.text(hour: 0) == "Still up?")
    }
}
