import Foundation
import Observation
import os.log

/// Manages workout history display and data export.
@Observable
final class HistoryViewModel {

    var workouts: [WorkoutSession] = []
    var isLoading = false
    var alertContext: AlertContext?

    private let logger = Logger(subsystem: AppLogger.subsystem, category: "History")
    private var store: WorkoutStore?

    init() {
        do {
            store = try WorkoutStore()
        } catch {
            logger.error("Failed to init WorkoutStore: \(error.localizedDescription)")
        }
    }

    func loadWorkouts() {
        isLoading = true
        defer { isLoading = false }

        do {
            workouts = try store?.fetchAll() ?? []
            logger.info("Loaded \(self.workouts.count) workouts")
        } catch {
            logger.error("Failed to load workouts: \(error.localizedDescription)")
            alertContext = AlertContext(error: .workoutSaveFailed(error.localizedDescription))
        }
    }

    func deleteWorkout(_ session: WorkoutSession) {
        do {
            try store?.delete(session)
            workouts.removeAll { $0.id == session.id }
            logger.info("Deleted workout: \(session.title)")
        } catch {
            logger.error("Delete failed: \(error.localizedDescription)")
        }
    }

    func exportJSON() -> Data? {
        do {
            return try store?.exportAsJSON()
        } catch {
            logger.error("Export failed: \(error.localizedDescription)")
            alertContext = AlertContext(error: .exportFailed(error.localizedDescription))
            return nil
        }
    }

    // MARK: - Statistics

    var totalWorkoutCount: Int { workouts.count }

    var totalReps: Int {
        workouts.reduce(0) { $0 + $1.totalReps }
    }

    var averageFormScore: Double {
        guard !workouts.isEmpty else { return 0 }
        let sum = workouts.reduce(0.0) { $0 + $1.averageFormScore }
        return sum / Double(workouts.count)
    }

    var totalCalories: Double {
        workouts.reduce(0.0) { $0 + $1.caloriesEstimate }
    }

    var thisWeekWorkouts: [WorkoutSession] {
        let calendar = Calendar.current
        let weekStart = calendar.dateInterval(of: .weekOfYear, for: Date())?.start ?? Date()
        return workouts.filter { $0.startTime >= weekStart }
    }
}
