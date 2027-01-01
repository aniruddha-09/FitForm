import Foundation

/// Abstraction for rep counting logic.
protocol RepCountingEngineProtocol {
    /// Process a new pose and return a rep event if one was detected.
    mutating func processPose(_ pose: BodyPose, exercise: ExerciseType) -> RepEvent?

    /// Reset the engine for a new set.
    mutating func reset()
}

/// Represents a detected rep completion.
struct RepEvent {
    let repNumber: Int
    let formScore: FormScore
    let bottomAngle: Double // key angle at the bottom of the rep
    let timestamp: TimeInterval
}
