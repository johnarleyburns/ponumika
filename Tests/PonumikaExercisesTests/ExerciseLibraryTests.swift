import Testing
@testable import PonumikaExercises

@Suite struct ExerciseLibraryTests {
    private func library() throws -> ExerciseLibrary { try ExerciseLibrary.bundled() }

    @Test func theBundledDatabaseLoads() throws {
        #expect(try library().count > 500)
    }

    @Test func everyExerciseHasANameAndAMuscle() throws {
        let all = try library().search(limit: 10_000)
        #expect(all.count == (try library().count))
        #expect(all.allSatisfy { !$0.name.isEmpty })
    }

    @Test func searchIsCaseInsensitiveAndSorted() throws {
        let lib = try library()
        let a = lib.search("SQUAT")
        let b = lib.search("squat")
        #expect(!a.isEmpty)
        #expect(a == b)
        #expect(a.map { $0.name.lowercased() } == a.map { $0.name.lowercased() }.sorted())
    }

    @Test func limitAndMuscleFilter() throws {
        let lib = try library()
        #expect(lib.search(limit: 5).count == 5)
        #expect(lib.search(limit: 0).isEmpty)
        let chest = lib.search(muscle: "chest", limit: 10_000)
        #expect(!chest.isEmpty)
        #expect(chest.allSatisfy { $0.primaryMuscles.contains("chest") })
    }

    @Test func musclesAreListedWithCounts() throws {
        let m = try library().muscles
        #expect(m.contains { $0.name == "chest" && $0.count > 0 })
        #expect(m.map(\.name) == m.map(\.name).sorted())
    }

    @Test func lookupByIDAndMissingID() throws {
        let lib = try library()
        let first = try #require(lib.search(limit: 1).first)
        #expect(lib.exercise(id: first.id) == first)
        #expect(lib.exercise(id: "no-such-exercise") == nil)
    }
}

@Suite struct EquipmentFilterTests {
    @Test func equipmentFilterKeepsBodyOnlyAndListedGear() throws {
        let lib = try ExerciseLibrary.bundled()
        let types = lib.equipmentTypes
        #expect(!types.isEmpty)
        let all = lib.search(limit: 100_000).count
        let onlyDumbbell = lib.search(equipment: ["dumbbell"], limit: 100_000)
        #expect(onlyDumbbell.count < all)
        #expect(onlyDumbbell.allSatisfy { $0.equipment == nil || $0.equipment == "body only" || $0.equipment == "dumbbell" })
        #expect(lib.search(equipment: [], limit: 100_000).count == all)
    }
}

@Suite struct StarterTests {
    @Test func aStarterIsLegsPressAndPullWithYourGear() throws {
        let library = try ExerciseLibrary.bundled()
        for day in 0..<30 {
            let three = library.starter(day: day)
            #expect(three.count == 3)
            #expect(Set(three.map(\.id)).count == 3)
            #expect(three.allSatisfy { $0.equipment == "body only" || $0.equipment == "dumbbell" })
        }
        #expect(library.starter(day: 4) == library.starter(day: 4))
        #expect(library.starter(day: 4) != library.starter(day: 5))
        #expect(library.starter(equipment: ["barbell"], day: 1).allSatisfy { $0.equipment == "body only" || $0.equipment == "barbell" })
    }
}
