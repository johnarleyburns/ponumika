import Testing
@testable import PonumikaCore

@Suite struct WeightUnitTests {
    @Test func poundsShowAsWholeNumbers() {
        #expect(WeightUnit.lb.display(pounds: 135) == 135)
    }

    @Test func kilogramsShowToTheNearestHalf() {
        #expect(WeightUnit.kg.display(pounds: 135) == 61.5)
        #expect(WeightUnit.kg.display(pounds: 45) == 20.5)
    }

    @Test func roundTripsThroughKilograms() {
        let lb = WeightUnit.kg.pounds(fromDisplay: 60)
        #expect(WeightUnit.kg.display(pounds: lb) == 60)
    }

    @Test func stepsMatchTheUnit() {
        #expect(WeightUnit.lb.step == 5)
        #expect(WeightUnit.kg.step == 2.5)
    }
}
