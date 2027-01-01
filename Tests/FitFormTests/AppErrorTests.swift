import Testing
import Foundation
@testable import FitForm

@Suite("AppError Tests")
struct AppErrorTests {

    @Test("All errors have descriptions")
    func errorDescriptions() {
        let errors: [AppError] = [
            .cameraAccessDenied,
            .cameraUnavailable,
            .poseDetectionFailed("test"),
            .noPoseDetected,
            .exerciseClassificationFailed,
            .healthKitNotAvailable,
            .healthKitAuthorizationDenied,
            .healthKitSaveFailed("test"),
            .workoutSaveFailed("test"),
            .exportFailed("test"),
            .unknown("test")
        ]

        for error in errors {
            #expect(!error.errorDescription.isEmpty)
        }
    }

    @Test("All errors have recovery suggestions")
    func recoverySuggestions() {
        let errors: [AppError] = [
            .cameraAccessDenied,
            .cameraUnavailable,
            .poseDetectionFailed("test"),
            .healthKitNotAvailable,
        ]

        for error in errors {
            #expect(!error.recoverySuggestion.isEmpty)
        }
    }

    @Test("AlertContext from error")
    func alertContext() {
        let context = AlertContext(error: .cameraAccessDenied)
        #expect(!context.title.isEmpty)
        #expect(!context.message.isEmpty)
    }
}
