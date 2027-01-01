import Foundation

/// User-configurable workout and detection settings.
struct WorkoutSettings: Codable {
    var countdownSeconds: Int = 3
    var restBetweenSets: TimeInterval = 60
    var audioFeedbackEnabled: Bool = true
    var hapticFeedbackEnabled: Bool = true
    var voiceCoachEnabled: Bool = true
    var showSkeletonOverlay: Bool = true
    var showFormFeedback: Bool = true
    var showRepCounter: Bool = true
    var autoDetectExercise: Bool = false
    var poseConfidenceThreshold: Float = 0.5
    var frameSkipInterval: Int = 2
    var formStrictnessLevel: FormStrictness = .moderate
    var saveToHealthKit: Bool = true
    var showCalorieEstimate: Bool = true

    enum FormStrictness: String, Codable, CaseIterable {
        case lenient
        case moderate
        case strict

        var displayName: String {
            switch self {
            case .lenient: "Lenient"
            case .moderate: "Moderate"
            case .strict: "Strict"
            }
        }

        /// Minimum form score to count a rep.
        var minFormScore: Double {
            switch self {
            case .lenient: 40
            case .moderate: 55
            case .strict: 70
            }
        }

        /// Angle tolerance in degrees for form checks.
        var angleTolerance: Double {
            switch self {
            case .lenient: 25
            case .moderate: 15
            case .strict: 10
            }
        }
    }

    // MARK: - Persistence

    private static let key = "com.fitform.workoutSettings"

    static func load() -> WorkoutSettings {
        guard let data = UserDefaults.standard.data(forKey: key),
              let settings = try? JSONDecoder().decode(WorkoutSettings.self, from: data)
        else { return WorkoutSettings() }
        return settings
    }

    func save() {
        guard let data = try? JSONEncoder().encode(self) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }
}
