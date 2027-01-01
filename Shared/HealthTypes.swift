import HealthKit
import PonumikaCore

/// What both apps ask Apple Health for, and how our activities are named there. The
/// iPhone and the Watch ask for the same, so you answer once.
enum HealthTypes {
    static var share: Set<HKSampleType> {
        [HKObjectType.workoutType(), HKSeriesType.workoutRoute(), HKQuantityType(.activeEnergyBurned),
         HKQuantityType(.distanceWalkingRunning), HKQuantityType(.distanceCycling)]
    }

    static var read: Set<HKObjectType> {
        [HKQuantityType(.heartRate), HKQuantityType(.activeEnergyBurned),
         HKQuantityType(.distanceWalkingRunning), HKQuantityType(.distanceCycling)]
    }

    static func configuration(for entry: CatalogEntry, outdoor: Bool) -> HKWorkoutConfiguration {
        let c = HKWorkoutConfiguration()
        c.activityType = activityType(entry.figureID)
        c.locationType = outdoor ? .outdoor : .indoor
        if c.activityType == .swimming {
            // A pool needs a length. Swim distance is not saved, so this one is never shown.
            c.swimmingLocationType = .pool
            c.lapLength = HKQuantity(unit: .meter(), doubleValue: 25)
        }
        return c
    }

    private static func activityType(_ figureID: String) -> HKWorkoutActivityType {
        switch figureID {
        case "walk": .walking
        case "run": .running
        case "cyc": .cycling
        case "row": .rowing
        case "swim": .swimming
        case "ell": .elliptical
        case "stairs": .stairClimbing
        case "str": .traditionalStrengthTraining
        case "box": .boxing
        case "dance": .cardioDance
        case "yoga": .yoga
        default: .other
        }
    }
}
