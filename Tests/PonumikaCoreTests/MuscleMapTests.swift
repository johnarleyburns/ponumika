import Testing
@testable import PonumikaCore

@Suite struct MuscleMapTests {
    private let squat = MuscleMap(primary: ["quadriceps", "glutes"], secondary: ["adductors", "glutes"])

    @Test func primaryWinsAndBothSidesAreColoured() {
        #expect(squat.secondary == ["adductors"])
        #expect(squat.layers(.back).first { $0.muscle == "glutes" }?.role == .primary)
        #expect(squat.layers(.front).first { $0.muscle == "quadriceps" }?.role == .primary)
        #expect(!squat.layers(.front).contains { $0.muscle == "glutes" })
    }

    @Test func aSmallMuscleTakesItsNeighboursColour() {
        #expect(squat.layers(.front).first { $0.muscle == "hip_flexors" }?.role == .secondary)
        let own = MuscleMap(primary: ["hip_flexors"], secondary: ["adductors"])
        #expect(own.layers(.front).first { $0.muscle == "hip_flexors" }?.role == .primary)
        #expect(MuscleMap(primary: [], secondary: []).layers(.front).isEmpty)
    }

    @Test func namesRead() {
        #expect(MuscleMap.list(["lower_back", "lats"]) == "lower back, lats")
        #expect(MuscleMap(primary: ["lats"], secondary: []).spoken == "Muscles worked. Primary: lats. Secondary: none.")
    }
}
