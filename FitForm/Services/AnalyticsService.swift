import Foundation
import os.log

/// Lightweight, privacy-first analytics — all data stays on-device.
final class AnalyticsService: @unchecked Sendable {

    static let shared = AnalyticsService()

    private let logger = Logger(subsystem: AppLogger.subsystem, category: "Analytics")
    private let queue = DispatchQueue(label: "com.fitform.analytics")
    private var events: [[String: Any]] = []

    private init() {}

    // MARK: - Event Tracking

    func track(_ event: AnalyticsEvent) {
        queue.async { [weak self] in
            let entry: [String: Any] = [
                "event": event.name,
                "properties": event.properties,
                "timestamp": ISO8601DateFormatter().string(from: Date())
            ]
            self?.events.append(entry)
            self?.logger.debug("Event: \(event.name)")
        }
    }

    // MARK: - Predefined Events

    func trackWorkoutStarted(exercise: ExerciseType) {
        track(AnalyticsEvent(
            name: "workout_started",
            properties: ["exercise": exercise.rawValue]
        ))
    }

    func trackWorkoutCompleted(duration: TimeInterval, reps: Int, avgScore: Double, exercises: [String]) {
        track(AnalyticsEvent(
            name: "workout_completed",
            properties: [
                "duration_seconds": Int(duration),
                "total_reps": reps,
                "avg_form_score": Int(avgScore),
                "exercise_count": exercises.count
            ]
        ))
    }

    func trackRepCompleted(exercise: ExerciseType, formScore: Double) {
        track(AnalyticsEvent(
            name: "rep_completed",
            properties: [
                "exercise": exercise.rawValue,
                "form_score": Int(formScore)
            ]
        ))
    }

    func trackFormCorrection(exercise: ExerciseType, correction: String) {
        track(AnalyticsEvent(
            name: "form_correction",
            properties: [
                "exercise": exercise.rawValue,
                "correction": correction
            ]
        ))
    }

    func trackSettingsChanged(setting: String, value: String) {
        track(AnalyticsEvent(
            name: "settings_changed",
            properties: ["setting": setting, "value": value]
        ))
    }

    func trackExportCompleted() {
        track(AnalyticsEvent(name: "data_exported", properties: [:]))
    }

    // MARK: - Export

    func exportEvents() -> Data? {
        queue.sync {
            try? JSONSerialization.data(withJSONObject: events, options: .prettyPrinted)
        }
    }

    func clearEvents() {
        queue.async { [weak self] in
            self?.events.removeAll()
        }
    }
}

struct AnalyticsEvent {
    let name: String
    let properties: [String: Any]
}
