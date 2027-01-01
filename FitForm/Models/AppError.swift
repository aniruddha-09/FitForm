import Foundation

/// Unified error type for the app.
enum AppError: LocalizedError {
    case cameraAccessDenied
    case cameraUnavailable
    case poseDetectionFailed(String)
    case noPoseDetected
    case exerciseClassificationFailed
    case healthKitNotAvailable
    case healthKitAuthorizationDenied
    case healthKitSaveFailed(String)
    case workoutSaveFailed(String)
    case exportFailed
    case unknown(String)

    var errorDescription: String? {
        switch self {
        case .cameraAccessDenied:
            "Camera access is required for pose detection"
        case .cameraUnavailable:
            "Camera is not available on this device"
        case .poseDetectionFailed(let reason):
            "Pose detection failed: \(reason)"
        case .noPoseDetected:
            "No human pose detected in frame"
        case .exerciseClassificationFailed:
            "Could not identify the exercise"
        case .healthKitNotAvailable:
            "HealthKit is not available on this device"
        case .healthKitAuthorizationDenied:
            "HealthKit access was denied"
        case .healthKitSaveFailed(let reason):
            "Failed to save to Health: \(reason)"
        case .workoutSaveFailed(let reason):
            "Failed to save workout: \(reason)"
        case .exportFailed:
            "Failed to export workout data"
        case .unknown(let reason):
            "An error occurred: \(reason)"
        }
    }

    var recoverySuggestion: String? {
        switch self {
        case .cameraAccessDenied:
            "Go to Settings > Privacy > Camera and enable access for FitForm."
        case .cameraUnavailable:
            "FitForm requires a device with a camera."
        case .noPoseDetected:
            "Make sure your full body is visible to the camera."
        case .healthKitAuthorizationDenied:
            "Go to Settings > Health > Data Access to enable FitForm."
        default:
            nil
        }
    }
}

/// Alert context for presenting errors in SwiftUI.
struct AlertContext {
    let title: String
    let message: String

    init(error: AppError) {
        self.title = error.errorDescription ?? "Error"
        self.message = error.recoverySuggestion ?? "Please try again."
    }

    init(title: String, message: String) {
        self.title = title
        self.message = message
    }
}
