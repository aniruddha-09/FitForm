#if canImport(UIKit)
import UIKit
#endif

/// Semantic haptic feedback for workout events.
enum HapticManager {

    #if canImport(UIKit)
    private static let lightImpact = UIImpactFeedbackGenerator(style: .light)
    private static let mediumImpact = UIImpactFeedbackGenerator(style: .medium)
    private static let heavyImpact = UIImpactFeedbackGenerator(style: .heavy)
    private static let notification = UINotificationFeedbackGenerator()
    #endif

    /// Rep completed — medium impact.
    static func repCompleted() {
        #if canImport(UIKit)
        mediumImpact.impactOccurred()
        #endif
    }

    /// Set completed — heavy impact + success.
    static func setCompleted() {
        #if canImport(UIKit)
        heavyImpact.impactOccurred()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            notification.notificationOccurred(.success)
        }
        #endif
    }

    /// Form correction needed — warning notification.
    static func formCorrection() {
        #if canImport(UIKit)
        notification.notificationOccurred(.warning)
        #endif
    }

    /// Good form encouragement — light impact.
    static func goodForm() {
        #if canImport(UIKit)
        lightImpact.impactOccurred()
        #endif
    }

    /// Countdown tick — light impact.
    static func countdownTick() {
        #if canImport(UIKit)
        lightImpact.impactOccurred(intensity: 0.6)
        #endif
    }

    /// Workout started — heavy impact.
    static func workoutStarted() {
        #if canImport(UIKit)
        heavyImpact.impactOccurred()
        #endif
    }

    /// Error — error notification.
    static func error() {
        #if canImport(UIKit)
        notification.notificationOccurred(.error)
        #endif
    }
}
