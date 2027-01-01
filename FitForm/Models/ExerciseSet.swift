import Foundation
import SwiftData

/// A single set of an exercise within a workout session.
@Model
final class ExerciseSet {

    var id: UUID
    var exerciseTypeRaw: String
    var startTime: Date
    var endTime: Date?
    var targetReps: Int
    var completedReps: Int
    var formScoreOverall: Double
    var formBreakdownData: Data?
    var issuesData: Data?

    @Relationship(inverse: \WorkoutSession.sets) var session: WorkoutSession?

    init(
        exerciseType: ExerciseType,
        targetReps: Int = 0,
        startTime: Date = Date()
    ) {
        self.id = UUID()
        self.exerciseTypeRaw = exerciseType.rawValue
        self.startTime = startTime
        self.targetReps = targetReps > 0 ? targetReps : exerciseType.defaultTargetReps
        self.completedReps = 0
        self.formScoreOverall = 0
    }

    // MARK: - Computed

    var exerciseType: ExerciseType {
        ExerciseType(rawValue: exerciseTypeRaw) ?? .squat
    }

    var duration: TimeInterval {
        (endTime ?? Date()).timeIntervalSince(startTime)
    }

    var formattedDuration: String {
        let seconds = Int(duration)
        return seconds < 60 ? "\(seconds)s" : "\(seconds / 60)m \(seconds % 60)s"
    }

    var isComplete: Bool {
        endTime != nil
    }

    var formGrade: String {
        FormScore(overall: formScoreOverall, breakdown: formBreakdown, issues: issues).grade
    }

    // MARK: - Form Data

    var formBreakdown: [String: Double] {
        guard let data = formBreakdownData else { return [:] }
        return (try? JSONDecoder().decode([String: Double].self, from: data)) ?? [:]
    }

    func setFormBreakdown(_ breakdown: [String: Double]) {
        formBreakdownData = try? JSONEncoder().encode(breakdown)
    }

    var issues: [String] {
        guard let data = issuesData else { return [] }
        return (try? JSONDecoder().decode([String].self, from: data)) ?? []
    }

    func setIssues(_ issues: [String]) {
        issuesData = try? JSONEncoder().encode(issues)
    }

    // MARK: - Rep Tracking

    func recordRep(formScore: FormScore) {
        completedReps += 1
        // Running average of form scores
        let weight = 1.0 / Double(completedReps)
        formScoreOverall = formScoreOverall * (1 - weight) + formScore.overall * weight
    }

    func complete() {
        endTime = Date()
    }
}
