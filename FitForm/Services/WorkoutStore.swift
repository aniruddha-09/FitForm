import Foundation
import SwiftData
import os.log

/// SwiftData-backed persistence for workout sessions.
final class WorkoutStore: WorkoutStoreProtocol {

    private let logger = Logger(subsystem: AppLogger.subsystem, category: "Data")
    private let modelContainer: ModelContainer
    private let modelContext: ModelContext

    init() throws {
        let schema = Schema([WorkoutSession.self, ExerciseSet.self])
        let configuration = ModelConfiguration(
            "FitFormWorkouts",
            schema: schema,
            isStoredInMemoryOnly: false
        )
        modelContainer = try ModelContainer(for: schema, configurations: [configuration])
        modelContext = ModelContext(modelContainer)
        modelContext.autosaveEnabled = true
        logger.info("WorkoutStore initialized")
    }

    // MARK: - CRUD

    func save(_ session: WorkoutSession) throws {
        modelContext.insert(session)
        try modelContext.save()
        logger.info("Saved workout: \(session.title)")
    }

    func fetchAll() throws -> [WorkoutSession] {
        let descriptor = FetchDescriptor<WorkoutSession>(
            sortBy: [SortDescriptor(\.startTime, order: .reverse)]
        )
        return try modelContext.fetch(descriptor)
    }

    func fetch(last count: Int) throws -> [WorkoutSession] {
        var descriptor = FetchDescriptor<WorkoutSession>(
            sortBy: [SortDescriptor(\.startTime, order: .reverse)]
        )
        descriptor.fetchLimit = count
        return try modelContext.fetch(descriptor)
    }

    func delete(_ session: WorkoutSession) throws {
        modelContext.delete(session)
        try modelContext.save()
        logger.info("Deleted workout: \(session.title)")
    }

    func deleteAll() throws {
        let sessions = try fetchAll()
        for session in sessions {
            modelContext.delete(session)
        }
        try modelContext.save()
        logger.info("Deleted all workouts")
    }

    // MARK: - Export

    func exportAsJSON() throws -> Data {
        let sessions = try fetchAll()
        let exportData = sessions.map { session -> [String: Any] in
            var dict: [String: Any] = [
                "id": session.id.uuidString,
                "title": session.title,
                "startTime": ISO8601DateFormatter().string(from: session.startTime),
                "totalReps": session.totalReps,
                "averageFormScore": session.averageFormScore,
                "caloriesEstimate": session.caloriesEstimate
            ]
            if let end = session.endTime {
                dict["endTime"] = ISO8601DateFormatter().string(from: end)
                dict["duration"] = session.duration
            }
            if let notes = session.notes {
                dict["notes"] = notes
            }
            dict["sets"] = session.sets.map { set -> [String: Any] in
                var setDict: [String: Any] = [
                    "exercise": set.exerciseTypeRaw,
                    "completedReps": set.completedReps,
                    "targetReps": set.targetReps,
                    "formScore": set.formScoreOverall,
                    "startTime": ISO8601DateFormatter().string(from: set.startTime)
                ]
                if let end = set.endTime {
                    setDict["endTime"] = ISO8601DateFormatter().string(from: end)
                }
                return setDict
            }
            return dict
        }

        return try JSONSerialization.data(withJSONObject: exportData, options: .prettyPrinted)
    }

    // MARK: - Statistics

    func totalWorkouts() throws -> Int {
        try fetchAll().count
    }

    func averageFormScore() throws -> Double {
        let sessions = try fetchAll()
        guard !sessions.isEmpty else { return 0 }
        let total = sessions.reduce(0.0) { $0 + $1.averageFormScore }
        return total / Double(sessions.count)
    }
}
