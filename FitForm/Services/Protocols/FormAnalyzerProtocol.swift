import Foundation

/// Abstraction for exercise form analysis.
protocol FormAnalyzerProtocol {
    /// Analyze form for a given pose and exercise.
    func analyze(pose: BodyPose, exercise: ExerciseType, settings: WorkoutSettings) -> [FormFeedback]

    /// Score the overall form of a rep from its pose history.
    func scoreRep(poses: [BodyPose], exercise: ExerciseType) -> FormScore
}
