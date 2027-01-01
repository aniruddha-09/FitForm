import Foundation

/// A predefined workout routine with ordered exercises.
struct WorkoutTemplate: Identifiable, Codable {

    let id: UUID
    let name: String
    let description: String
    let exercises: [TemplateExercise]
    let difficulty: Difficulty

    enum Difficulty: String, Codable, CaseIterable {
        case beginner
        case intermediate
        case advanced

        var displayName: String { rawValue.capitalized }

        var color: String {
            switch self {
            case .beginner: "green"
            case .intermediate: "orange"
            case .advanced: "red"
            }
        }
    }

    struct TemplateExercise: Codable {
        let exerciseType: String
        let targetReps: Int
        let sets: Int

        var exercise: ExerciseType? {
            ExerciseType(rawValue: exerciseType)
        }
    }

    // MARK: - Built-in Templates

    static let builtIn: [WorkoutTemplate] = [
        WorkoutTemplate(
            id: UUID(uuidString: "00000001-0000-0000-0000-000000000001")!,
            name: "Full Body Basics",
            description: "A balanced routine hitting all major muscle groups.",
            exercises: [
                TemplateExercise(exerciseType: "squat", targetReps: 12, sets: 3),
                TemplateExercise(exerciseType: "pushup", targetReps: 10, sets: 3),
                TemplateExercise(exerciseType: "lunge", targetReps: 10, sets: 2),
                TemplateExercise(exerciseType: "plank", targetReps: 30, sets: 2)
            ],
            difficulty: .beginner
        ),
        WorkoutTemplate(
            id: UUID(uuidString: "00000002-0000-0000-0000-000000000002")!,
            name: "Upper Body Strength",
            description: "Focus on arms, shoulders, and chest.",
            exercises: [
                TemplateExercise(exerciseType: "pushup", targetReps: 15, sets: 4),
                TemplateExercise(exerciseType: "shoulderPress", targetReps: 12, sets: 3),
                TemplateExercise(exerciseType: "bicepCurl", targetReps: 12, sets: 3),
                TemplateExercise(exerciseType: "plank", targetReps: 45, sets: 2)
            ],
            difficulty: .intermediate
        ),
        WorkoutTemplate(
            id: UUID(uuidString: "00000003-0000-0000-0000-000000000003")!,
            name: "Lower Body Power",
            description: "Build leg and glute strength.",
            exercises: [
                TemplateExercise(exerciseType: "squat", targetReps: 15, sets: 4),
                TemplateExercise(exerciseType: "lunge", targetReps: 12, sets: 3),
                TemplateExercise(exerciseType: "deadlift", targetReps: 10, sets: 3),
                TemplateExercise(exerciseType: "jumpingJack", targetReps: 20, sets: 2)
            ],
            difficulty: .intermediate
        ),
        WorkoutTemplate(
            id: UUID(uuidString: "00000004-0000-0000-0000-000000000004")!,
            name: "HIIT Burner",
            description: "High-intensity interval training for max calorie burn.",
            exercises: [
                TemplateExercise(exerciseType: "burpee", targetReps: 10, sets: 4),
                TemplateExercise(exerciseType: "jumpingJack", targetReps: 25, sets: 3),
                TemplateExercise(exerciseType: "squat", targetReps: 15, sets: 3),
                TemplateExercise(exerciseType: "pushup", targetReps: 12, sets: 3),
                TemplateExercise(exerciseType: "situp", targetReps: 15, sets: 3)
            ],
            difficulty: .advanced
        ),
        WorkoutTemplate(
            id: UUID(uuidString: "00000005-0000-0000-0000-000000000005")!,
            name: "Core Crusher",
            description: "Target your core from every angle.",
            exercises: [
                TemplateExercise(exerciseType: "plank", targetReps: 45, sets: 3),
                TemplateExercise(exerciseType: "situp", targetReps: 15, sets: 3),
                TemplateExercise(exerciseType: "deadlift", targetReps: 10, sets: 2),
                TemplateExercise(exerciseType: "squat", targetReps: 12, sets: 2)
            ],
            difficulty: .intermediate
        )
    ]
}
