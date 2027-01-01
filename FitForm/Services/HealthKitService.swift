import Foundation
import HealthKit
import os.log

/// Manages HealthKit authorization and workout data persistence.
final class HealthKitService: @unchecked Sendable {

    private let logger = Logger(subsystem: AppLogger.subsystem, category: "HealthKit")
    private let healthStore = HKHealthStore()

    var isAvailable: Bool { HKHealthStore.isHealthDataAvailable() }

    // MARK: - Authorization

    func requestAuthorization() async throws {
        guard isAvailable else {
            throw AppError.healthKitNotAvailable
        }

        let typesToWrite: Set<HKSampleType> = [
            HKQuantityType.workoutType(),
            HKQuantityType(.activeEnergyBurned)
        ]

        let typesToRead: Set<HKObjectType> = [
            HKQuantityType.workoutType(),
            HKQuantityType(.activeEnergyBurned),
            HKQuantityType(.heartRate)
        ]

        do {
            try await healthStore.requestAuthorization(toShare: typesToWrite, read: typesToRead)
            logger.info("HealthKit authorization granted")
        } catch {
            logger.error("HealthKit authorization failed: \(error.localizedDescription)")
            throw AppError.healthKitAuthorizationDenied
        }
    }

    // MARK: - Save Workout

    func saveWorkout(
        startDate: Date,
        endDate: Date,
        totalCalories: Double,
        exerciseTypes: [String]
    ) async throws {
        guard isAvailable else {
            throw AppError.healthKitNotAvailable
        }

        let workout = HKWorkout(
            activityType: .functionalStrengthTraining,
            start: startDate,
            end: endDate,
            duration: endDate.timeIntervalSince(startDate),
            totalEnergyBurned: HKQuantity(unit: .kilocalorie(), doubleValue: totalCalories),
            totalDistance: nil,
            metadata: [
                HKMetadataKeyWorkoutBrandName: "FitForm",
                "FitFormExercises": exerciseTypes.joined(separator: ", ")
            ]
        )

        do {
            try await healthStore.save(workout)
            logger.info("Workout saved to HealthKit: \(totalCalories, format: .fixed(precision: 0)) kcal")

            // Save calorie sample
            let caloriesSample = HKQuantitySample(
                type: HKQuantityType(.activeEnergyBurned),
                quantity: HKQuantity(unit: .kilocalorie(), doubleValue: totalCalories),
                start: startDate,
                end: endDate
            )
            try await healthStore.save(caloriesSample)
        } catch {
            logger.error("Failed to save workout: \(error.localizedDescription)")
            throw AppError.healthKitSaveFailed(error.localizedDescription)
        }
    }

    // MARK: - Read Recent Workouts

    func fetchRecentWorkouts(limit: Int = 10) async throws -> [HKWorkout] {
        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)
        let predicate = HKQuery.predicateForWorkouts(with: .functionalStrengthTraining)

        return try await withCheckedThrowingContinuation { continuation in
            let query = HKSampleQuery(
                sampleType: HKWorkoutType.workoutType(),
                predicate: predicate,
                limit: limit,
                sortDescriptors: [sortDescriptor]
            ) { _, results, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }
                let workouts = (results as? [HKWorkout]) ?? []
                continuation.resume(returning: workouts)
            }
            healthStore.execute(query)
        }
    }
}
