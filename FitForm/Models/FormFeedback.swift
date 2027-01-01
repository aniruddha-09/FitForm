import Foundation

/// Real-time form feedback for an exercise.
struct FormFeedback: Identifiable, Sendable {
    let id = UUID()
    let type: FeedbackType
    let message: String
    let severity: Severity
    let joint: JointName?
    let timestamp: Date

    init(type: FeedbackType, message: String, severity: Severity, joint: JointName? = nil) {
        self.type = type
        self.message = message
        self.severity = severity
        self.joint = joint
        self.timestamp = Date()
    }

    enum FeedbackType: String, Codable {
        case goodForm
        case correction
        case warning
        case repComplete
        case setComplete
        case encouragement
    }

    enum Severity: Int, Comparable, Codable {
        case info = 0
        case mild = 1
        case moderate = 2
        case critical = 3

        static func < (lhs: Severity, rhs: Severity) -> Bool {
            lhs.rawValue < rhs.rawValue
        }
    }

    /// Spoken text for audio feedback.
    var spokenText: String {
        switch type {
        case .goodForm: "Good form"
        case .correction: message
        case .warning: "Watch your \(message)"
        case .repComplete: "Rep"
        case .setComplete: "Set complete"
        case .encouragement: message
        }
    }

    var systemImage: String {
        switch type {
        case .goodForm: "checkmark.circle.fill"
        case .correction: "exclamationmark.triangle.fill"
        case .warning: "exclamationmark.circle.fill"
        case .repComplete: "plus.circle.fill"
        case .setComplete: "flag.checkered"
        case .encouragement: "star.fill"
        }
    }

    var color: String {
        switch severity {
        case .info: "#34C759"
        case .mild: "#FFD60A"
        case .moderate: "#FF9500"
        case .critical: "#FF3B30"
        }
    }
}

/// Aggregated form score for a rep or set.
struct FormScore: Codable, Sendable {
    let overall: Double // 0-100
    let breakdown: [String: Double] // e.g. "Depth": 85, "Back Alignment": 92
    let issues: [String]

    var grade: String {
        switch overall {
        case 90...100: "A+"
        case 80..<90: "A"
        case 70..<80: "B"
        case 60..<70: "C"
        case 50..<60: "D"
        default: "F"
        }
    }

    var isGoodForm: Bool { overall >= 70 }
}
