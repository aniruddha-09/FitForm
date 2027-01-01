import Foundation

/// App-wide constants organized by domain.
enum AppConstants {

    enum Camera {
        static let preferredFrameRate = 30
        static let defaultResolution = "1920x1080"
    }

    enum Pose {
        static let minConfidence: Float = 0.3
        static let minJointsForDetection = 8
        static let poseHistorySize = 10
    }

    enum Exercise {
        static let repCooldownMs: Double = 500
        static let formFeedbackCooldownMs: Double = 2000
        static let encouragementInterval: TimeInterval = 30
        static let defaultRestTime: TimeInterval = 60
    }

    enum FormAnalysis {
        static let perfectScoreThreshold: Double = 90
        static let goodScoreThreshold: Double = 70
        static let poorScoreThreshold: Double = 50
    }

    enum UI {
        static let overlayAnimationDuration: Double = 0.2
        static let feedbackDisplayDuration: Double = 2.0
        static let countdownSeconds = 3
    }

    enum Colors {
        static let goodForm = "#34C759"
        static let okForm = "#FFD60A"
        static let poorForm = "#FF9500"
        static let badForm = "#FF3B30"
        static let skeleton = "#00D4FF"
        static let jointHighlight = "#FF6B35"
        static let background = "#1C1C1E"
        static let cardBackground = "#2C2C2E"

        static func formColor(score: Double) -> String {
            switch score {
            case 90...100: goodForm
            case 70..<90: okForm
            case 50..<70: poorForm
            default: badForm
            }
        }
    }

    enum HealthKit {
        static let caloriesPerRep: [String: Double] = [
            "squat": 0.32,
            "pushup": 0.36,
            "lunge": 0.28,
            "plank": 0.05, // per second
            "jumpingJack": 0.20,
            "bicepCurl": 0.15,
            "shoulderPress": 0.22,
            "deadlift": 0.40,
            "situp": 0.10,
            "burpee": 0.50,
        ]
    }
}
