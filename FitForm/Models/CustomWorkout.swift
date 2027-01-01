import Foundation

/// A user-created workout routine stored locally.
struct CustomWorkout: Identifiable, Codable {

    let id: UUID
    var name: String
    var exercises: [CustomExerciseEntry]
    var createdDate: Date
    var lastUsedDate: Date?

    struct CustomExerciseEntry: Identifiable, Codable {
        let id: UUID
        var exerciseType: String
        var targetReps: Int
        var sets: Int

        var exercise: ExerciseType? {
            ExerciseType(rawValue: exerciseType)
        }

        init(exerciseType: ExerciseType, targetReps: Int = 12, sets: Int = 3) {
            self.id = UUID()
            self.exerciseType = exerciseType.rawValue
            self.targetReps = targetReps
            self.sets = sets
        }
    }

    init(name: String, exercises: [CustomExerciseEntry] = []) {
        self.id = UUID()
        self.name = name
        self.exercises = exercises
        self.createdDate = Date()
    }

    // MARK: - Persistence

    private static let storageKey = "customWorkouts"

    static func loadAll() -> [CustomWorkout] {
        guard let data = UserDefaults.standard.data(forKey: storageKey) else { return [] }
        return (try? JSONDecoder().decode([CustomWorkout].self, from: data)) ?? []
    }

    static func saveAll(_ workouts: [CustomWorkout]) {
        if let data = try? JSONEncoder().encode(workouts) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }
}
