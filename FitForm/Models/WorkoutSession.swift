import Foundation
import SwiftData

/// A complete workout session containing multiple exercise sets.
@Model
final class WorkoutSession {

    var id: UUID
    var startTime: Date
    var endTime: Date?
    var title: String

    @Relationship(deleteRule: .cascade) var sets: [ExerciseSet]

    var caloriesEstimate: Double
    var averageFormScore: Double
    var notes: String

    init(
        title: String = "",
        startTime: Date = Date()
    ) {
        self.id = UUID()
        self.startTime = startTime
        self.title = title.isEmpty ? Self.generateTitle(from: startTime) : title
        self.sets = []
        self.caloriesEstimate = 0
        self.averageFormScore = 0
        self.notes = ""
    }

    // MARK: - Computed

    var duration: TimeInterval {
        (endTime ?? Date()).timeIntervalSince(startTime)
    }

    var formattedDuration: String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    var totalReps: Int {
        sets.reduce(0) { $0 + $1.completedReps }
    }

    var exerciseTypes: [String] {
        Array(Set(sets.map(\.exerciseTypeRaw))).sorted()
    }

    var exerciseCount: Int {
        Set(sets.map(\.exerciseTypeRaw)).count
    }

    // MARK: - Title Generation

    private static let titleFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "MMM d 'at' h:mm a"
        return f
    }()

    static func generateTitle(from date: Date) -> String {
        let hour = Calendar.current.component(.hour, from: date)
        let period: String
        switch hour {
        case 5..<12: period = "Morning"
        case 12..<17: period = "Afternoon"
        case 17..<21: period = "Evening"
        default: period = "Night"
        }
        return "\(period) Workout"
    }
}
