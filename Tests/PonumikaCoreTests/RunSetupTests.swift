import Testing
@testable import PonumikaCore

@Suite struct RunSetupTests {
    @Test func usualLengthsPlusUntilIEnd() {
        #expect(RunSetup.choices(for: "walk") == [.minutes(15), .minutes(30), .minutes(45), .minutes(60), .untilIEnd])
    }

    @Test func meditationOffersShorterLengths() {
        let c = RunSetup.choices(for: "med")
        #expect(c.first == .minutes(5))
        #expect(c.contains(.minutes(20)))
        #expect(c.last == .untilIEnd)
    }

    @Test func activitiesWithTheirOwnScreensOrNoLengthOfferNone() {
        for id in ["str", "box", "yoga", "drive"] { #expect(RunSetup.choices(for: id).isEmpty, "\(id)") }
        #expect(RunSetup.hasOwnSetup("box") && !RunSetup.hasOwnSetup("walk"))
    }

    @Test func defaultChoiceIsOneOfTheChoices() {
        for e in ActivityCatalog.all where !RunSetup.choices(for: e.id).isEmpty {
            #expect(RunSetup.choices(for: e.id).contains(RunSetup.defaultChoice(for: e.id)), "\(e.id)")
        }
    }

    @Test func choiceBecomesThePlansLength() {
        let walk = ActivityCatalog.entry(id: "walk")!
        #expect(RunPlan(entry: walk, choice: .minutes(45)).duration == .fixed(seconds: 2700))
        #expect(RunPlan(entry: walk, choice: .untilIEnd).duration == .indefinite)
    }

    @Test func titles() {
        #expect(LengthChoice.minutes(30).title == "30 min")
        #expect(LengthChoice.untilIEnd.title == "Until I end")
    }
}
